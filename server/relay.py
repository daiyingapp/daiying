#!/usr/bin/env python3
"""Daiying metadata relay — a tiny, dependency-free TMDB proxy.

The Android app talks to this service (HTTPS :9443) instead of TMDB directly,
because TMDB is not reliably reachable from mainland China networks. The TMDB
read token stays on the server. Responses are shaped for the app's Movie model
(see server/README.md), so the upstream source can be changed later without
touching the app.

Standard library only (Python 3.9+).
"""

from __future__ import annotations

import json
import mimetypes
import os
import re
import ssl
import sys
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.error import HTTPError, URLError
from urllib.parse import parse_qs, unquote, urlencode, urlsplit
from urllib.request import Request, urlopen

VERSION = "0.1.0"

TMDB_TOKEN = os.environ.get("TMDB_TOKEN", "").strip()
TMDB_API_KEY = os.environ.get("TMDB_API_KEY", "").strip()
TMDB_API_BASE = os.environ.get("TMDB_API_BASE", "https://api.themoviedb.org/3").rstrip("/")
IMAGE_BASE = os.environ.get("IMAGE_BASE", "https://image.tmdb.org/t/p").rstrip("/")
PUBLIC_BASE_URL = os.environ.get("PUBLIC_BASE_URL", "").strip().rstrip("/")
PORT = int(os.environ.get("RELAY_PORT", "9443"))
CERT_PATH = os.environ.get("CERT_PATH", "/run/daiying-relay/fullchain.pem")
KEY_PATH = os.environ.get("KEY_PATH", "/run/daiying-relay/privkey.pem")
CACHE_DIR = os.environ.get("CACHE_DIR", "/var/cache/daiying-relay")
RATE_LIMIT_PER_MINUTE = int(os.environ.get("RATE_LIMIT_PER_MINUTE", "300"))
MAX_IMAGE_BYTES = 8 * 1024 * 1024

IMAGE_SIZES = {"w92", "w154", "w185", "w342", "w500", "w780", "w1280", "h632", "original"}
IMAGE_NAME_RE = re.compile(r"^[A-Za-z0-9_-]+\.(?:jpg|jpeg|png|webp)$", re.IGNORECASE)

# Common TMDB genre ids. Movie and TV share some ids; the detail endpoint uses
# the localized names returned by TMDB itself, so this list is only for search results.
GENRE_NAMES = {
    28: "动作", 12: "冒险", 16: "动画", 35: "喜剧", 80: "犯罪", 99: "纪录片",
    18: "剧情", 10751: "家庭", 14: "奇幻", 36: "历史", 27: "恐怖", 10402: "音乐",
    9648: "悬疑", 10749: "爱情", 878: "科幻", 10770: "电视电影", 53: "惊悚",
    10752: "战争", 37: "西部", 10759: "动作冒险", 10762: "儿童", 10763: "新闻",
    10764: "真人秀", 10765: "科幻奇幻", 10766: "肥皂剧", 10767: "脱口秀", 10768: "战争政治",
}


class UpstreamError(Exception):
    """A sanitized error from TMDB or the image CDN."""

    def __init__(self, status: int | None = None):
        super().__init__("upstream_error")
        self.status = status


class TTLCache:
    def __init__(self, ttl_seconds: float, max_entries: int):
        self.ttl = ttl_seconds
        self.max_entries = max_entries
        self._data: dict[str, tuple[float, object]] = {}
        self._lock = threading.Lock()

    def get(self, key: str):
        with self._lock:
            entry = self._data.get(key)
            if not entry:
                return None
            expires_at, value = entry
            if time.monotonic() >= expires_at:
                self._data.pop(key, None)
                return None
            return value

    def set(self, key: str, value: object) -> None:
        now = time.monotonic()
        with self._lock:
            if len(self._data) >= self.max_entries:
                expired = [k for k, (exp, _) in self._data.items() if exp <= now]
                for k in expired:
                    self._data.pop(k, None)
                while len(self._data) >= self.max_entries:
                    self._data.pop(next(iter(self._data)), None)
            self._data[key] = (now + self.ttl, value)


class RateLimiter:
    """Simple fixed-window, per-IP limit; good enough for a small prototype."""

    def __init__(self, limit_per_minute: int):
        self.limit = limit_per_minute
        self._buckets: dict[str, tuple[float, int]] = {}
        self._lock = threading.Lock()

    def allow(self, key: str) -> bool:
        now = time.monotonic()
        with self._lock:
            if len(self._buckets) > 5000:
                self._buckets = {k: v for k, v in self._buckets.items() if now - v[0] < 60}
            started_at, count = self._buckets.get(key, (now, 0))
            if now - started_at >= 60:
                self._buckets[key] = (now, 1)
                return True
            if count >= self.limit:
                return False
            self._buckets[key] = (started_at, count + 1)
            return True


search_cache = TTLCache(ttl_seconds=300, max_entries=256)
detail_cache = TTLCache(ttl_seconds=6 * 3600, max_entries=512)
rate_limiter = RateLimiter(RATE_LIMIT_PER_MINUTE)
image_dir = os.path.join(CACHE_DIR, "images")


def tmdb_get(path: str, params: dict | None = None) -> dict:
    query = dict(params or {})
    query.setdefault("language", "zh-CN")
    headers = {"Accept": "application/json", "User-Agent": f"DaiyingRelay/{VERSION}"}
    if TMDB_TOKEN:
        headers["Authorization"] = "Bearer " + TMDB_TOKEN
    elif TMDB_API_KEY:
        query["api_key"] = TMDB_API_KEY
    else:
        raise UpstreamError(None)
    url = TMDB_API_BASE + path + "?" + urlencode(query)
    request = Request(url, headers=headers)
    try:
        with urlopen(request, timeout=20) as response:
            return json.loads(response.read().decode("utf-8"))
    except HTTPError as exc:
        raise UpstreamError(exc.code) from None
    except (URLError, TimeoutError, OSError, ValueError, UnicodeDecodeError):
        raise UpstreamError(None) from None


def _year(date_text: object) -> int | None:
    if isinstance(date_text, str) and len(date_text) >= 4 and date_text[:4].isdigit():
        return int(date_text[:4])
    return None


def _rating(value: object) -> float | None:
    if isinstance(value, (int, float)) and value > 0:
        return round(float(value), 1)
    return None


def _poster_path(item: dict) -> str | None:
    path = item.get("poster_path")
    return path if isinstance(path, str) and path.startswith("/") else None


def _genre_names(genre_ids: object) -> list[str]:
    if not isinstance(genre_ids, list):
        return []
    return [GENRE_NAMES[g] for g in genre_ids if isinstance(g, int) and g in GENRE_NAMES]


def normalize_search_item(item: dict) -> dict | None:
    media_type = item.get("media_type")
    if media_type not in ("movie", "tv"):
        return None
    raw_id = item.get("id")
    if not isinstance(raw_id, int):
        return None
    is_tv = media_type == "tv"
    title = item.get("name") if is_tv else item.get("title")
    original = item.get("original_name") if is_tv else item.get("original_title")
    date_text = item.get("first_air_date") if is_tv else item.get("release_date")
    return {
        "id": f"tmdb-{media_type}-{raw_id}",
        "title": (title or original or "未命名").strip(),
        "originalTitle": original if isinstance(original, str) and original.strip() else None,
        "type": media_type,
        "year": _year(date_text),
        "overview": (item.get("overview") or "").strip(),
        "genres": _genre_names(item.get("genre_ids")),
        "rating": _rating(item.get("vote_average")),
        "runtimeMinutes": None,
        "seasons": None,
        "episodes": None,
        "posterPath": _poster_path(item),
        "source": "tmdb",
    }


def normalize_detail(media_type: str, tmdb_id: int, data: dict) -> dict:
    is_tv = media_type == "tv"
    title = data.get("name") if is_tv else data.get("title")
    original = data.get("original_name") if is_tv else data.get("original_title")
    date_text = data.get("first_air_date") if is_tv else data.get("release_date")
    genres = data.get("genres") if isinstance(data.get("genres"), list) else []
    genre_names = [g.get("name") for g in genres if isinstance(g, dict) and g.get("name")]
    return {
        "id": f"tmdb-{media_type}-{tmdb_id}",
        "title": (title or original or "未命名").strip(),
        "originalTitle": original if isinstance(original, str) and original.strip() else None,
        "type": media_type,
        "year": _year(date_text),
        "overview": (data.get("overview") or "").strip(),
        "genres": genre_names,
        "rating": _rating(data.get("vote_average")),
        "runtimeMinutes": data.get("runtime") if not is_tv else None,
        "seasons": data.get("number_of_seasons") if is_tv else None,
        "episodes": data.get("number_of_episodes") if is_tv else None,
        "posterPath": _poster_path(data),
        "source": "tmdb",
    }


def parse_movie_id(movie_id: str) -> tuple[str, int] | None:
    parts = movie_id.split("-")
    if len(parts) != 3 or parts[0] != "tmdb" or parts[1] not in ("movie", "tv"):
        return None
    if not parts[2].isdigit():
        return None
    return parts[1], int(parts[2])


def with_poster_url(movie: dict, base_url: str) -> dict:
    result = dict(movie)
    poster_path = result.get("posterPath")
    result["posterUrl"] = f"{base_url}/img/w500{poster_path}" if poster_path else None
    return result


def load_image(size: str, filename: str) -> tuple[bytes, str]:
    extension = filename.rsplit(".", 1)[-1].lower()
    mime = {"jpg": "image/jpeg", "jpeg": "image/jpeg", "png": "image/png", "webp": "image/webp"}[extension]
    cache_path = os.path.join(image_dir, size, filename)
    try:
        with open(cache_path, "rb") as handle:
            return handle.read(), mime
    except FileNotFoundError:
        pass
    except OSError:
        pass

    request = Request(
        f"{IMAGE_BASE}/{size}/{filename}",
        headers={"Accept": "image/*", "User-Agent": f"DaiyingRelay/{VERSION}"},
    )
    try:
        with urlopen(request, timeout=30) as response:
            content_type = response.headers.get_content_type() or mime
            data = response.read(MAX_IMAGE_BYTES + 1)
    except HTTPError as exc:
        raise UpstreamError(exc.code) from None
    except (URLError, TimeoutError, OSError):
        raise UpstreamError(None) from None
    if len(data) > MAX_IMAGE_BYTES:
        raise UpstreamError(413)
    if not content_type.startswith("image/"):
        raise UpstreamError(None)

    try:
        os.makedirs(os.path.dirname(cache_path), exist_ok=True)
        temporary = f"{cache_path}.{threading.get_ident()}.tmp"
        with open(temporary, "wb") as handle:
            handle.write(data)
        os.replace(temporary, cache_path)
    except OSError:
        pass  # still serve the bytes even if the disk cache could not be written
    return data, content_type


class RelayHandler(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    server_version = f"DaiyingRelay/{VERSION}"

    def log_message(self, fmt: str, *args) -> None:
        # Deliberately quiet: request lines can contain user search queries.
        pass

    def _base_url(self) -> str:
        if PUBLIC_BASE_URL:
            return PUBLIC_BASE_URL
        host = self.headers.get("Host") or f"localhost:{PORT}"
        return f"https://{host}"

    def _send(self, status: int, body: bytes, content_type: str, cache_control: str) -> None:
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", cache_control)
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Access-Control-Allow-Origin", "*")
        self.end_headers()
        try:
            self.wfile.write(body)
        except (BrokenPipeError, ConnectionResetError):
            pass

    def _send_json(self, status: int, payload: object, cache_control: str = "no-store") -> None:
        body = json.dumps(payload, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
        self._send(status, body, "application/json; charset=utf-8", cache_control)

    def _error(self, status: int, code: str, message: str) -> None:
        self._send_json(status, {"error": code, "message": message})

    def do_GET(self) -> None:  # noqa: N802 (stdlib naming)
        try:
            self._route()
        except UpstreamError as exc:
            print(f"upstream error status={exc.status}", flush=True)
            if exc.status == 404:
                self._error(404, "not_found", "Not found.")
            else:
                self._error(502, "upstream_unavailable", "Movie data service is temporarily unavailable.")
        except (BrokenPipeError, ConnectionResetError):
            pass
        except Exception as exc:  # keep the service alive; never log request contents
            print(f"handler error type={type(exc).__name__}", flush=True)
            try:
                self._error(500, "internal_error", "Internal server error.")
            except Exception:
                pass

    def do_POST(self) -> None:  # noqa: N802
        self._error(405, "method_not_allowed", "Only GET is supported.")

    do_PUT = do_POST
    do_DELETE = do_POST
    do_PATCH = do_POST

    def _route(self) -> None:
        parsed = urlsplit(self.path)
        path = unquote(parsed.path)

        if path == "/healthz":
            self._send_json(200, {"ok": True, "service": "daiying-relay", "version": VERSION})
            return

        client_ip = self.client_address[0] if self.client_address else "unknown"
        if not rate_limiter.allow(client_ip):
            self._error(429, "rate_limited", "Too many requests; try again in a minute.")
            return

        if path == "/v1/search":
            self._handle_search(parse_qs(parsed.query))
            return
        if path.startswith("/v1/detail/"):
            self._handle_detail(path[len("/v1/detail/"):].strip("/"))
            return
        if path.startswith("/img/"):
            self._handle_image(path[len("/img/"):])
            return
        self._error(404, "not_found", "Unknown endpoint.")

    def _handle_search(self, query: dict[str, list[str]]) -> None:
        raw_query = (query.get("q") or [""])[0].strip()
        if not raw_query or len(raw_query) > 100:
            self._error(400, "invalid_query", "Query parameter q is required (1-100 characters).")
            return
        page_text = (query.get("page") or ["1"])[0]
        page = int(page_text) if page_text.isdigit() else 1
        if page < 1 or page > 5:
            self._error(400, "invalid_page", "page must be between 1 and 5.")
            return

        cache_key = f"{raw_query.casefold()}|{page}"
        movies = search_cache.get(cache_key)
        if movies is None:
            data = tmdb_get("/search/multi", {
                "query": raw_query,
                "include_adult": "false",
                "page": str(page),
            })
            movies = []
            seen: set[str] = set()
            for raw in data.get("results", []) if isinstance(data.get("results"), list) else []:
                normalized = normalize_search_item(raw) if isinstance(raw, dict) else None
                if normalized and normalized["id"] not in seen:
                    seen.add(normalized["id"])
                    movies.append(normalized)
            search_cache.set(cache_key, movies)

        base_url = self._base_url()
        self._send_json(
            200,
            {"query": raw_query, "page": page, "results": [with_poster_url(m, base_url) for m in movies]},
            "public, max-age=300",
        )

    def _handle_detail(self, movie_id: str) -> None:
        parsed = parse_movie_id(movie_id)
        if parsed is None:
            self._error(400, "invalid_id", "Expected an id like tmdb-movie-157336 or tmdb-tv-1396.")
            return
        media_type, tmdb_id = parsed
        movie = detail_cache.get(movie_id)
        if movie is None:
            data = tmdb_get(f"/{media_type}/{tmdb_id}")
            movie = normalize_detail(media_type, tmdb_id, data)
            detail_cache.set(movie_id, movie)
        self._send_json(200, with_poster_url(movie, self._base_url()), "public, max-age=3600")

    def _handle_image(self, rest: str) -> None:
        parts = rest.split("/")
        if len(parts) != 2:
            self._error(400, "invalid_image_path", "Expected /img/{size}/{filename}.")
            return
        size, filename = parts
        if size not in IMAGE_SIZES or not IMAGE_NAME_RE.fullmatch(filename):
            self._error(400, "invalid_image_path", "Unsupported image size or filename.")
            return
        data, content_type = load_image(size, filename)
        self._send(200, data, content_type, "public, max-age=86400")


class RelayServer(ThreadingHTTPServer):
    daemon_threads = True
    allow_reuse_address = True


def main() -> None:
    if not TMDB_TOKEN and not TMDB_API_KEY:
        print("TMDB_TOKEN (or TMDB_API_KEY) is not configured", flush=True)
        sys.exit(2)
    os.makedirs(image_dir, exist_ok=True)
    try:
        os.chmod(image_dir, 0o750)
    except OSError:
        pass
    context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    context.minimum_version = ssl.TLSVersion.TLSv1_2
    context.load_cert_chain(CERT_PATH, KEY_PATH)
    server = RelayServer(("0.0.0.0", PORT), RelayHandler)
    server.socket = context.wrap_socket(server.socket, server_side=True)
    print(f"daiying-relay {VERSION} listening on :{PORT}", flush=True)
    server.serve_forever()


if __name__ == "__main__":
    main()

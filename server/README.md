# 待影数据转发服务（metadata relay）

这是一个单文件、纯 Python 标准库的小服务：手机 App 不直连 TMDB，而是请求这台服务器，
由服务器带上 TMDB 凭据取数据并转发海报。这样：

- TMDB 的令牌只保存在服务器（`/etc/daiying-relay.env`），不进 App、不进仓库；
- 国内手机只需要能访问我们自己的域名/端口；
- App 面向的是我们自己的精简数据结构，以后换数据源只改这一层。

部署环境：Azure Japan East 的 `hxiang`（Ubuntu 24.04，aarch64，1 GiB 内存），
HTTPS 端口 **9443**，复用已有的 Let's Encrypt 证书（`20-222-22-227.sslip.io`）。
现有 Xray（443）和订阅服务（8443）不受影响。

## 接口

Base URL（示例）：`https://20-222-22-227.sslip.io:9443`

| 方法 | 路径 | 说明 |
| --- | --- | --- |
| GET | `/healthz` | `{"ok":true,"service":"daiying-relay","version":"0.1.0"}` |
| GET | `/v1/search?q=星际穿越` | 搜电影/剧集，过滤掉人物结果；只取第 1 页 |
| GET | `/v1/detail/tmdb-movie-157336` | 影片/剧集详情 |
| GET | `/img/w500/<poster-file>.jpg` | 海报转发 + 服务器磁盘缓存 |
| GET | `/img/w342/…`、`/img/w185/…` 等 | 支持 `w92 w154 w185 w342 w500 w780 w1280 h632 original` |

`/v1/search` 返回：

```json
{
  "query": "星际穿越",
  "page": 1,
  "results": [
    {
      "id": "tmdb-movie-157336",
      "title": "星际穿越",
      "originalTitle": "Interstellar",
      "type": "movie",
      "year": 2014,
      "overview": "……",
      "genres": ["冒险", "剧情", "科幻"],
      "rating": 8.5,
      "runtimeMinutes": null,
      "seasons": null,
      "episodes": null,
      "posterPath": "/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg",
      "posterUrl": "https://20-222-22-227.sslip.io:9443/img/w500/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg",
      "source": "tmdb"
    }
  ]
}
```

`/v1/detail/{id}` 返回单个同样的对象，电影带 `runtimeMinutes`，剧集带 `seasons`、`episodes`。
`id` 形如 `tmdb-movie-{tmdbId}` 或 `tmdb-tv-{tmdbId}`；`type` 是 `movie` 或 `tv`。
App 的 `Movie` 模型可以直接对应这些字段。

错误统一为 `{"error":"code","message":"..."}`：

| 状态码 | 场景 |
| --- | --- |
| 400 | 缺少/非法的 `q`、`id` 或图片路径 |
| 404 | 未知路径，或 TMDB 上不存在该影片 |
| 429 | 同一 IP 超过每分钟请求上限（默认 300，可通过环境变量调整） |
| 502 | TMDB/图片源暂时不可用（不泄露上游细节） |

## 行为与边界

- 内存缓存：搜索 5 分钟，详情 6 小时；最多 256/512 条，避免无限增长。
- 海报：落盘到 `/var/cache/daiying-relay/images/{size}/`，单张上限 8 MiB；
  仅允许白名单尺寸和 `jpg/jpeg/png/webp` 文件名，避免路径穿越。
- 只记录极简错误类别，不记录搜索词、令牌或完整请求行。
- 不提供登录、限流计数持久化、图片缓存容量回收——留给后续迭代。
- 依赖只有 Python 3 标准库，不需要 Node/Go/Docker。

## 文件与部署位置（服务器）

```
/opt/daiying-relay/relay.py            # 本仓库 server/relay.py
/etc/daiying-relay.env                 # 真实 TMDB 令牌（600，root；不提交）
/etc/systemd/system/daiying-relay.service
/var/cache/daiying-relay/images/...    # 海报缓存（属主 daiying）
```

系统用户 `daiying`（非 root）运行服务；systemd 的 `ExecStartPre=+…` 用 root 权限把
`/etc/letsencrypt/live/20-222-22-227.sslip.io/` 下的当前证书复制到 `/run/daiying-relay/`，
服务每次重启都会重新复制，所以证书续期后重启即可换新证书。

certbot 的 deploy hook（`/etc/letsencrypt/renewal-hooks/deploy/reload-sub.sh`）里增加了
`systemctl try-restart daiying-relay`，续期时会一并重启本服务。

NSG `hxiang-nsg` 增加一条入站规则：TCP 9443，Allow，优先级 310，来源 `*`。

## 手工验证

```bash
curl -sS https://20-222-22-227.sslip.io:9443/healthz
curl -sS --get https://20-222-22-227.sslip.io:9443/v1/search --data-urlencode 'q=星际穿越'
curl -sS https://20-222-22-227.sslip.io:9443/v1/detail/tmdb-tv-1396
curl -sS -o /tmp/poster.jpg -w '%{http_code} %{size_download}\n' \
  https://20-222-22-227.sslip.io:9443/img/w500/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg
```

## 本地配置（仓库根目录，不提交）

`tmdb-api-key.txt`、`.tooling/` 都在 `.gitignore` 里；服务器上的真实凭据只在
`/etc/daiying-relay.env`。部署脚本和运维 CLI 不属于 App 构建产物。

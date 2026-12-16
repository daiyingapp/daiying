import '../domain/movie.dart';

/// 转发服务 /v1 接口的 DTO。只在 data 层使用，不直接流入 UI。
class MovieDto {
  const MovieDto({
    required this.id,
    required this.title,
    this.originalTitle,
    required this.type,
    this.year,
    this.overview = '',
    this.genres = const [],
    this.rating,
    this.runtimeMinutes,
    this.seasons,
    this.episodes,
    this.posterUrl,
    this.source = 'tmdb',
  });

  final String id;
  final String title;
  final String? originalTitle;
  final String type;
  final int? year;
  final String overview;
  final List<String> genres;
  final double? rating;
  final int? runtimeMinutes;
  final int? seasons;
  final int? episodes;
  final String? posterUrl;
  final String source;

  factory MovieDto.fromJson(Map<String, dynamic> json) {
    return MovieDto(
      id: json['id'] as String,
      title: json['title'] as String? ?? '未命名',
      originalTitle: json['originalTitle'] as String?,
      type: json['type'] as String? ?? 'movie',
      year: (json['year'] as num?)?.toInt(),
      overview: json['overview'] as String? ?? '',
      genres: (json['genres'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(growable: false),
      rating: (json['rating'] as num?)?.toDouble(),
      runtimeMinutes: (json['runtimeMinutes'] as num?)?.toInt(),
      seasons: (json['seasons'] as num?)?.toInt(),
      episodes: (json['episodes'] as num?)?.toInt(),
      posterUrl: json['posterUrl'] as String?,
      source: json['source'] as String? ?? 'tmdb',
    );
  }

  factory MovieDto.fromDomain(Movie movie) {
    return MovieDto(
      id: movie.id,
      title: movie.title,
      originalTitle: movie.originalTitle,
      type: movie.type == MediaType.tv ? 'tv' : 'movie',
      year: movie.year,
      overview: movie.overview,
      genres: movie.genres,
      rating: movie.rating,
      runtimeMinutes: movie.runtimeMinutes,
      seasons: movie.seasons,
      episodes: movie.episodes,
      posterUrl: movie.posterUrl,
      source: movie.source,
    );
  }

  Movie toDomain() {
    return Movie(
      id: id,
      title: title,
      originalTitle: originalTitle,
      type: type == 'tv' ? MediaType.tv : MediaType.movie,
      year: year,
      overview: overview,
      genres: genres,
      rating: rating,
      runtimeMinutes: runtimeMinutes,
      seasons: seasons,
      episodes: episodes,
      posterUrl: posterUrl,
      source: source,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'originalTitle': originalTitle,
      'type': type,
      'year': year,
      'overview': overview,
      'genres': genres,
      'rating': rating,
      'runtimeMinutes': runtimeMinutes,
      'seasons': seasons,
      'episodes': episodes,
      'posterUrl': posterUrl,
      'source': source,
    };
  }
}

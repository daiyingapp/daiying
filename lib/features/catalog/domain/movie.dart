/// 影片类型。与转发服务的 `type` 字段（movie / tv）对应。
enum MediaType {
  movie,
  tv;

  String get label => this == MediaType.movie ? '电影' : '剧集';
}

/// 影片/剧集 domain 实体：纯 Dart，不依赖 Flutter 或平台。
class Movie {
  const Movie({
    required this.id,
    required this.title,
    this.originalTitle,
    this.type = MediaType.movie,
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
  final MediaType type;
  final int? year;
  final String overview;
  final List<String> genres;
  final double? rating;
  final int? runtimeMinutes;
  final int? seasons;
  final int? episodes;
  final String? posterUrl;
  final String source;

  /// 列表卡片上的单行信息：类型 · 年份 · 前两个类型标签
  String get metaLine {
    final parts = <String>[
      type.label,
      if (year != null) year.toString(),
      if (genres.isNotEmpty) genres.take(2).join(' / '),
    ];
    return parts.join(' · ');
  }

  String? get durationLabel {
    if (type == MediaType.movie) {
      return runtimeMinutes == null ? null : '片长 $runtimeMinutes 分钟';
    }
    if (seasons == null) return null;
    return '共 $seasons 季${episodes == null ? '' : ' · $episodes 集'}';
  }
}

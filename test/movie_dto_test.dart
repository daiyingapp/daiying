import 'package:flutter_test/flutter_test.dart';

import 'package:daiying/features/catalog/data/movie_dto.dart';
import 'package:daiying/features/catalog/domain/movie.dart';

void main() {
  test('MovieDto 解析转发服务的 /v1/detail 响应', () {
    final json = <String, dynamic>{
      'id': 'tmdb-movie-157336',
      'title': '星际穿越',
      'originalTitle': 'Interstellar',
      'type': 'movie',
      'year': 2014,
      'overview': '一部关于时间与引力的电影。',
      'genres': ['冒险', '剧情', '科幻'],
      'rating': 8.5,
      'runtimeMinutes': 169,
      'seasons': null,
      'episodes': null,
      'posterUrl': 'https://example.test/poster.jpg',
      'posterPath': '/poster.jpg',
      'source': 'tmdb',
      'unknownField': 'ignored',
    };

    final movie = MovieDto.fromJson(json).toDomain();

    expect(movie.id, 'tmdb-movie-157336');
    expect(movie.title, '星际穿越');
    expect(movie.originalTitle, 'Interstellar');
    expect(movie.type, MediaType.movie);
    expect(movie.year, 2014);
    expect(movie.rating, 8.5);
    expect(movie.runtimeMinutes, 169);
    expect(movie.genres, ['冒险', '剧情', '科幻']);
    expect(movie.posterUrl, 'https://example.test/poster.jpg');
    expect(movie.metaLine, '电影 · 2014 · 冒险 / 剧情');
    expect(movie.durationLabel, '片长 169 分钟');
  });

  test('剧集 DTO、快照 roundtrip 与类型映射', () {
    const tv = Movie(
      id: 'tmdb-tv-225008',
      title: '漫长的季节',
      type: MediaType.tv,
      seasons: 1,
      episodes: 12,
    );
    final restored = MovieDto.fromJson(
      MovieDto.fromDomain(tv).toJson(),
    ).toDomain();

    expect(restored.type, MediaType.tv);
    expect(restored.seasons, 1);
    expect(restored.episodes, 12);
    expect(restored.durationLabel, '共 1 季 · 12 集');
  });

  test('缺省字段容错', () {
    final movie = MovieDto.fromJson({'id': 'x', 'title': 'x'}).toDomain();
    expect(movie.type, MediaType.movie);
    expect(movie.overview, '');
    expect(movie.genres, isEmpty);
    expect(movie.rating, isNull);
  });
}

import '../domain/movie.dart';
import '../domain/movie_catalog.dart';

/// 阶段 5 的固定片目：与线上 TMDB 数据同结构，方便先把完整交互跑通。
/// 阶段 7 会用 RelayCatalog（真实转发服务）替换它；UI 层不需要改。
class FixtureMovieCatalog implements MovieCatalog {
  const FixtureMovieCatalog();

  static const String _imageBase = 'https://20-222-22-227.sslip.io:9443/img/w500';

  static const List<Movie> movies = [
    Movie(
      id: 'tmdb-movie-157336',
      title: '星际穿越',
      originalTitle: 'Interstellar',
      type: MediaType.movie,
      year: 2014,
      overview: '一支先驱者团队肩负人类历史上最重要的使命。前飞行员、如今务农的库珀不得不离开家人和濒临崩溃的地球，率领探险队前往银河系之外，寻找人类在星辰间延续未来的可能。',
      genres: ['冒险', '剧情', '科幻'],
      rating: 8.5,
      runtimeMinutes: 169,
      posterUrl: '$_imageBase/spQm5r317XPNHK1941ChWmqzkZs.jpg',
    ),
    Movie(
      id: 'tmdb-movie-693134',
      title: '沙丘2',
      originalTitle: 'Dune: Part Two',
      type: MediaType.movie,
      year: 2024,
      overview: '保罗·厄崔迪与契妮及弗雷曼人结盟，踏上向摧毁其家族的阴谋者复仇之路。面对挚爱与已知宇宙命运之间的抉择，他必须努力阻止自己预见到的可怕未来。',
      genres: ['科幻', '冒险'],
      rating: 8.1,
      runtimeMinutes: 166,
      posterUrl: '$_imageBase/aYKyogZGZmrdn5QdEzPvViBkkVZ.jpg',
    ),
    Movie(
      id: 'tmdb-tv-225008',
      title: '漫长的季节',
      originalTitle: 'The Long Season',
      type: MediaType.tv,
      year: 2023,
      overview: '小城桦林，出租司机王响做梦也没想到，他还有机会遇到一个他此生最想遇到、又最怕遇到的人。是仇人还是故人？遇到了就得有交代。',
      genres: ['犯罪', '剧情', '悬疑'],
      rating: 8.9,
      seasons: 1,
      episodes: 12,
      posterUrl: '$_imageBase/tJLiKDYdfMskFkJXV1HnaQAdpGf.jpg',
    ),
    Movie(
      id: 'tmdb-movie-843',
      title: '花样年华',
      originalTitle: 'In the Mood for Love',
      type: MediaType.movie,
      year: 2000,
      overview: '1962年的香港，报馆编辑周慕云与妻子搬进一间住满上海人的公寓，同一天搬来的还有在贸易公司工作的苏丽珍和她的丈夫。由于各自的伴侣常常不在家，两人渐渐熟络起来。',
      genres: ['剧情', '爱情'],
      rating: 8.1,
      runtimeMinutes: 99,
      posterUrl: '$_imageBase/ivyPPBVdDcwJy8LI8xccDFZqIaU.jpg',
    ),
    Movie(
      id: 'tmdb-movie-872585',
      title: '奥本海默',
      originalTitle: 'Oppenheimer',
      type: MediaType.movie,
      year: 2023,
      overview: '第二次世界大战期间，莱斯利·格罗夫斯将军任命物理学家 J. 罗伯特·奥本海默负责绝密的曼哈顿计划。奥本海默与一众科学家历经数年，终于研制出原子弹，却也从此背负起沉重的历史责任。',
      genres: ['剧情', '历史', '战争'],
      rating: 8.0,
      runtimeMinutes: 181,
      posterUrl: '$_imageBase/rsIPinYsOSzTMQgy1cRZwzuMUzs.jpg',
    ),
    Movie(
      id: 'tmdb-movie-129',
      title: '千与千寻',
      originalTitle: 'Spirited Away',
      type: MediaType.movie,
      year: 2001,
      overview: '十岁少女荻野千寻随父母搬家途中，误入神秘的神灵世界。父母因擅自取食而被变成猪，为了救回父母，千寻不得不在魔女汤婆婆经营的汤屋中工作，并渐渐找回自己的名字。',
      genres: ['动画', '家庭', '奇幻', '冒险'],
      rating: 8.5,
      runtimeMinutes: 125,
      posterUrl: '$_imageBase/dnwMqbndJpOEhoVqjlMU9U7LFle.jpg',
    ),
  ];

  static const List<String> suggestions = [
    '星际穿越',
    '漫长的季节',
    '沙丘2',
    '花样年华',
    '奥本海默',
    '千与千寻',
  ];

  @override
  Future<List<Movie>> search(String query) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return movies
        .where(
          (movie) =>
              movie.title.toLowerCase().contains(q) ||
              (movie.originalTitle?.toLowerCase().contains(q) ?? false),
        )
        .toList(growable: false);
  }

  @override
  Future<Movie?> detail(String movieId) async {
    for (final movie in movies) {
      if (movie.id == movieId) return movie;
    }
    return null;
  }
}

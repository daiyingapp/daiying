import 'movie.dart';

/// 影片目录数据源接口。阶段 5 用固定 fixtures；阶段 7 替换为 Azure 转发服务。
abstract interface class MovieCatalog {
  Future<List<Movie>> search(String query);

  Future<Movie?> detail(String movieId);
}

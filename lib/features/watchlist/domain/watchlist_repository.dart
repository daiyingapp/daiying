import '../../catalog/domain/movie.dart';
import 'watch_item.dart';

/// 待看/已看清单的仓储接口。presentation 只依赖它，不直接接触 Drift。
abstract interface class WatchlistRepository {
  Stream<List<WatchItem>> watchItems();

  /// 加入待看或更新计划日期。如果已看完，会重新变为待看（清空 watchedAt）。
  Future<void> plan(Movie movie, DateTime date);

  Future<void> remove(String movieId);

  /// 标记看完，写入评分（1–5）与一句话短评（可选）。
  Future<void> markWatched(
    String movieId, {
    required int rating,
    String note = '',
    DateTime? watchedOn,
  });
}

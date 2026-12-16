import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/catalog/data/fixture_movie_catalog.dart';
import '../features/catalog/domain/movie.dart';
import '../features/catalog/domain/movie_catalog.dart';
import '../features/watchlist/data/app_database.dart';
import '../features/watchlist/data/drift_watchlist_repository.dart';
import '../features/watchlist/domain/watch_item.dart';
import '../features/watchlist/domain/watchlist_repository.dart';

/// 全局依赖入口：UI 只通过 Provider 获取仓储与数据源。
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.open();
  ref.onDispose(db.close);
  return db;
});

final watchlistRepositoryProvider = Provider<WatchlistRepository>((ref) {
  return DriftWatchlistRepository(ref.watch(appDatabaseProvider));
});

/// 待看/已看列表流。Drift 会在写入后自动推送新值。
final watchlistProvider = StreamProvider<List<WatchItem>>((ref) {
  return ref.watch(watchlistRepositoryProvider).watchItems();
});

/// 阶段 5 使用固定 fixtures；阶段 7 只需把这里替换成 RelayCatalog。
final movieCatalogProvider = Provider<MovieCatalog>((ref) {
  return const FixtureMovieCatalog();
});

final movieDetailProvider = FutureProvider.family<Movie?, String>((ref, id) {
  return ref.watch(movieCatalogProvider).detail(id);
});

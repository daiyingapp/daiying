import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/date/plan_date.dart';
import '../../catalog/data/movie_dto.dart';
import '../../catalog/domain/movie.dart';
import '../domain/watch_item.dart';
import '../domain/watchlist_repository.dart';
import 'app_database.dart';

/// Drift/SQLite 的 WatchlistRepository 实现（Android 与 iOS 共用）。
class DriftWatchlistRepository implements WatchlistRepository {
  DriftWatchlistRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<WatchItem>> watchItems() {
    final query = _db.select(_db.watchItems);
    return query.watch().map(
          (rows) => rows.map(_toDomain).toList(growable: false),
        );
  }

  @override
  Future<void> plan(Movie movie, DateTime date) async {
    final movieJson = jsonEncode(MovieDto.fromDomain(movie).toJson());
    final plannedDate = formatIsoDate(date);
    final existing = await (_db.select(_db.watchItems)
          ..where((t) => t.movieId.equals(movie.id)))
        .getSingleOrNull();

    if (existing == null) {
      await _db.into(_db.watchItems).insert(
            WatchItemsCompanion.insert(
              movieId: movie.id,
              movieJson: movieJson,
              plannedDate: plannedDate,
              addedAt: DateTime.now(),
            ),
          );
      return;
    }

    await (_db.update(_db.watchItems)
          ..where((t) => t.movieId.equals(movie.id)))
        .write(
      WatchItemsCompanion(
        movieJson: Value(movieJson),
        plannedDate: Value(plannedDate),
        watched: const Value(false),
        watchedAt: const Value<String?>(null),
      ),
    );
  }

  @override
  Future<void> remove(String movieId) async {
    await (_db.delete(_db.watchItems)
          ..where((t) => t.movieId.equals(movieId)))
        .go();
  }

  @override
  Future<void> markWatched(
    String movieId, {
    required int rating,
    String note = '',
    DateTime? watchedOn,
  }) async {
    await (_db.update(_db.watchItems)
          ..where((t) => t.movieId.equals(movieId)))
        .write(
      WatchItemsCompanion(
        watched: const Value(true),
        watchedAt: Value(formatIsoDate(watchedOn ?? DateTime.now())),
        rating: Value<int?>(rating),
        note: Value(note.trim()),
      ),
    );
  }

  WatchItem _toDomain(WatchItemRow row) {
    final movie = MovieDto.fromJson(
      jsonDecode(row.movieJson) as Map<String, dynamic>,
    ).toDomain();
    return WatchItem(
      movie: movie,
      plannedDate: parseIsoDate(row.plannedDate) ?? DateTime(2000),
      addedAt: row.addedAt,
      watched: row.watched,
      watchedAt: parseIsoDate(row.watchedAt),
      rating: row.rating,
      note: row.note,
    );
  }
}

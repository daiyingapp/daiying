import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:daiying/features/catalog/domain/movie.dart';
import 'package:daiying/features/watchlist/data/app_database.dart';
import 'package:daiying/features/watchlist/data/drift_watchlist_repository.dart';

void main() {
  const movie = Movie(
    id: 'tmdb-movie-157336',
    title: '星际穿越',
    originalTitle: 'Interstellar',
    year: 2014,
    genres: ['冒险', '剧情', '科幻'],
  );
  const other = Movie(id: 'tmdb-tv-225008', title: '漫长的季节', type: MediaType.tv);

  late AppDatabase db;
  late DriftWatchlistRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = DriftWatchlistRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('plan 添加、改期、移除', () async {
    await repository.plan(movie, DateTime(2026, 12, 16));
    var items = await repository.watchItems().first;
    expect(items, hasLength(1));
    expect(items.single.movie.title, '星际穿越');
    expect(items.single.plannedDate, DateTime(2026, 12, 16));
    expect(items.single.watched, isFalse);
    expect(items.single.addedAt, isNotNull);

    await repository.plan(movie, DateTime(2026, 12, 19));
    items = await repository.watchItems().first;
    expect(items, hasLength(1));
    expect(items.single.plannedDate, DateTime(2026, 12, 19));

    await repository.plan(other, DateTime(2026, 12, 20));
    expect(await repository.watchItems().first, hasLength(2));

    await repository.remove(movie.id);
    items = await repository.watchItems().first;
    expect(items, hasLength(1));
    expect(items.single.movie.id, other.id);
  });

  test('markWatched 写入评分/短评/看完日期，重新 plan 回到待看', () async {
    await repository.plan(movie, DateTime(2026, 12, 16));
    await repository.markWatched(
      movie.id,
      rating: 5,
      note: '  好看到想再看一遍  ',
      watchedOn: DateTime(2026, 12, 17),
    );
    var item = (await repository.watchItems().first).single;
    expect(item.watched, isTrue);
    expect(item.rating, 5);
    expect(item.note, '好看到想再看一遍');
    expect(item.watchedAt, DateTime(2026, 12, 17));

    await repository.plan(movie, DateTime(2026, 12, 24));
    item = (await repository.watchItems().first).single;
    expect(item.watched, isFalse);
    expect(item.watchedAt, isNull);
    expect(item.plannedDate, DateTime(2026, 12, 24));
    expect(item.rating, 5);
    expect(item.note, '好看到想再看一遍');
  });
}

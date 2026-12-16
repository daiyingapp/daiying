import 'package:flutter_test/flutter_test.dart';

import 'package:daiying/core/date/plan_date.dart';
import 'package:daiying/features/catalog/domain/movie.dart';
import 'package:daiying/features/watchlist/domain/watch_item.dart';

void main() {
  group('date-only 工具', () {
    test('format / parse 往返一致，非法日期返回 null', () {
      final date = DateTime(2026, 12, 16);
      expect(formatIsoDate(date), '2026-12-16');
      expect(parseIsoDate('2026-12-16'), DateTime(2026, 12, 16));
      expect(parseIsoDate('2026-02-31'), isNull);
      expect(parseIsoDate('2026-2-1'), isNull);
      expect(parseIsoDate('not-a-date'), isNull);
      expect(parseIsoDate(null), isNull);
    });

    test('倒计时文案覆盖过期 / 今天 / 明天 / 未来', () {
      final today = DateTime(2026, 12, 16);
      expect(countdownLabel(DateTime(2026, 12, 10), today), '已过期 6 天');
      expect(countdownLabel(DateTime(2026, 12, 16), today), '就是今天');
      expect(countdownLabel(DateTime(2026, 12, 17), today), '明天见');
      expect(countdownLabel(DateTime(2026, 12, 19), today), '还有 3 天');
    });

    test('星期与最近周六', () {
      final wednesday = DateTime(2026, 12, 16);
      expect(weekdayLabel(wednesday), '周三');
      expect(nearestSaturday(wednesday), DateTime(2026, 12, 19));
      final saturday = DateTime(2026, 12, 19);
      expect(nearestSaturday(saturday), DateTime(2026, 12, 19));
      final sunday = DateTime(2026, 12, 20);
      expect(nearestSaturday(sunday), DateTime(2026, 12, 26));
    });
  });

  group('待看分组与排序', () {
    const movie = Movie(
      id: 'tmdb-movie-1',
      title: '沙丘2',
      type: MediaType.movie,
    );
    final today = DateTime(2026, 12, 16);

    WatchItem item(int day, {bool watched = false, int addedMinute = 0}) {
      return WatchItem(
        movie: movie,
        plannedDate: DateTime(2026, 12, day),
        addedAt: DateTime(2026, 12, 1, 0, addedMinute),
        watched: watched,
        watchedAt: watched ? DateTime(2026, 12, day) : null,
      );
    }

    test('按 今天 / 接下来 / 已过期 分组，且忽略已看', () {
      final items = [item(18, addedMinute: 2), item(16), item(10), item(17, watched: true)];
      final groups = groupPending(items, today);
      expect(groups[WatchBucket.today]!.map((e) => e.plannedDate.day), [16]);
      expect(groups[WatchBucket.upcoming]!.map((e) => e.plannedDate.day), [18]);
      expect(groups[WatchBucket.overdue]!.map((e) => e.plannedDate.day), [10]);
    });

    test('pending 按日期升序；watched 按看完日期倒序', () {
      final pending = sortPending([item(19), item(16), item(10), item(20, watched: true)]);
      expect(pending.map((e) => e.plannedDate.day), [10, 16, 19]);

      final watched = sortWatched([
        item(10, watched: true),
        item(16, watched: true),
      ]);
      expect(watched.map((e) => e.watchedAt!.day), [16, 10]);
    });
  });
}

import '../../features/watchlist/domain/watch_item.dart';

/// date-only 工具：不存时间戳，统一使用本地日期 + `yyyy-MM-dd` 字符串。
DateTime dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

String formatIsoDate(DateTime value) {
  final date = dateOnly(value);
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year.toString().padLeft(4, '0')}-$month-$day';
}

DateTime? parseIsoDate(Object? value) {
  if (value is! String) return null;
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
  if (match == null) return null;
  final year = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final day = int.parse(match.group(3)!);
  final date = DateTime(year, month, day);
  // Reject impossible dates like 2026-02-31 instead of letting DateTime normalize them.
  if (date.year != year || date.month != month || date.day != day) return null;
  return date;
}

String shortMonthDay(DateTime date) => '${date.month}月${date.day}日';

const _weekdayNames = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];

String weekdayLabel(DateTime date) => _weekdayNames[date.weekday - 1];

String countdownLabel(DateTime planned, DateTime today) {
  final days = dateOnly(planned).difference(dateOnly(today)).inDays;
  if (days == 0) return '就是今天';
  if (days == 1) return '明天见';
  if (days > 1) return '还有 $days 天';
  return '已过期 ${-days} 天';
}

enum WatchBucket { overdue, today, upcoming }

WatchBucket watchBucketFor(DateTime planned, DateTime today) {
  final target = dateOnly(planned);
  final current = dateOnly(today);
  if (target.isBefore(current)) return WatchBucket.overdue;
  if (target.isAtSameMomentAs(current)) return WatchBucket.today;
  return WatchBucket.upcoming;
}

/// 最近的一个周六（包含今天）。
DateTime nearestSaturday(DateTime today) {
  final delta = (DateTime.saturday - today.weekday) % 7;
  return dateOnly(today).add(Duration(days: delta));
}

/// 待看：按计划日期升序，再按加入时间升序。
List<WatchItem> sortPending(Iterable<WatchItem> items) {
  final result = items.where((item) => !item.watched).toList();
  result.sort((a, b) {
    final byDate = dateOnly(a.plannedDate).compareTo(dateOnly(b.plannedDate));
    if (byDate != 0) return byDate;
    return a.addedAt.compareTo(b.addedAt);
  });
  return result;
}

List<WatchItem> sortWatched(Iterable<WatchItem> items) {
  final result = items.where((item) => item.watched).toList();
  result.sort((a, b) => (b.watchedAt ?? dateOnly(DateTime(1970)))
      .compareTo(a.watchedAt ?? dateOnly(DateTime(1970))));
  return result;
}

Map<WatchBucket, List<WatchItem>> groupPending(
  Iterable<WatchItem> items,
  DateTime today,
) {
  final groups = <WatchBucket, List<WatchItem>>{
    WatchBucket.today: [],
    WatchBucket.upcoming: [],
    WatchBucket.overdue: [],
  };
  for (final item in sortPending(items)) {
    groups[watchBucketFor(item.plannedDate, today)]!.add(item);
  }
  return groups;
}

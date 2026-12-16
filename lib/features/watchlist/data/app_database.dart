import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// 待看记录表：影片资料以 JSON 快照保存，日期使用 `yyyy-MM-dd` 字符串。
@DataClassName('WatchItemRow')
class WatchItems extends Table {
  TextColumn get movieId => text()();
  TextColumn get movieJson => text()();
  TextColumn get plannedDate => text()();
  DateTimeColumn get addedAt => dateTime()();
  BoolColumn get watched => boolean().withDefault(const Constant(false))();
  TextColumn get watchedAt => text().nullable()();
  IntColumn get rating => integer().nullable()();
  TextColumn get note => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {movieId};
}

@DriftDatabase(tables: [WatchItems])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// App 运行时使用的连接（由 drift_flutter 选择 Android/iOS 的 SQLite 路径）。
  AppDatabase.open() : super(driftDatabase(name: 'daiying'));

  @override
  int get schemaVersion => 1;
}

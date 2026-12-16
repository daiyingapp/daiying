// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $WatchItemsTable extends WatchItems
    with TableInfo<$WatchItemsTable, WatchItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WatchItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _movieIdMeta = const VerificationMeta(
    'movieId',
  );
  @override
  late final GeneratedColumn<String> movieId = GeneratedColumn<String>(
    'movie_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _movieJsonMeta = const VerificationMeta(
    'movieJson',
  );
  @override
  late final GeneratedColumn<String> movieJson = GeneratedColumn<String>(
    'movie_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plannedDateMeta = const VerificationMeta(
    'plannedDate',
  );
  @override
  late final GeneratedColumn<String> plannedDate = GeneratedColumn<String>(
    'planned_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _watchedMeta = const VerificationMeta(
    'watched',
  );
  @override
  late final GeneratedColumn<bool> watched = GeneratedColumn<bool>(
    'watched',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("watched" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _watchedAtMeta = const VerificationMeta(
    'watchedAt',
  );
  @override
  late final GeneratedColumn<String> watchedAt = GeneratedColumn<String>(
    'watched_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<int> rating = GeneratedColumn<int>(
    'rating',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    movieId,
    movieJson,
    plannedDate,
    addedAt,
    watched,
    watchedAt,
    rating,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'watch_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<WatchItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('movie_id')) {
      context.handle(
        _movieIdMeta,
        movieId.isAcceptableOrUnknown(data['movie_id']!, _movieIdMeta),
      );
    } else if (isInserting) {
      context.missing(_movieIdMeta);
    }
    if (data.containsKey('movie_json')) {
      context.handle(
        _movieJsonMeta,
        movieJson.isAcceptableOrUnknown(data['movie_json']!, _movieJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_movieJsonMeta);
    }
    if (data.containsKey('planned_date')) {
      context.handle(
        _plannedDateMeta,
        plannedDate.isAcceptableOrUnknown(
          data['planned_date']!,
          _plannedDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_plannedDateMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    if (data.containsKey('watched')) {
      context.handle(
        _watchedMeta,
        watched.isAcceptableOrUnknown(data['watched']!, _watchedMeta),
      );
    }
    if (data.containsKey('watched_at')) {
      context.handle(
        _watchedAtMeta,
        watchedAt.isAcceptableOrUnknown(data['watched_at']!, _watchedAtMeta),
      );
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {movieId};
  @override
  WatchItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WatchItemRow(
      movieId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}movie_id'],
      )!,
      movieJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}movie_json'],
      )!,
      plannedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}planned_date'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
      watched: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}watched'],
      )!,
      watchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}watched_at'],
      ),
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rating'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
    );
  }

  @override
  $WatchItemsTable createAlias(String alias) {
    return $WatchItemsTable(attachedDatabase, alias);
  }
}

class WatchItemRow extends DataClass implements Insertable<WatchItemRow> {
  final String movieId;
  final String movieJson;
  final String plannedDate;
  final DateTime addedAt;
  final bool watched;
  final String? watchedAt;
  final int? rating;
  final String note;
  const WatchItemRow({
    required this.movieId,
    required this.movieJson,
    required this.plannedDate,
    required this.addedAt,
    required this.watched,
    this.watchedAt,
    this.rating,
    required this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['movie_id'] = Variable<String>(movieId);
    map['movie_json'] = Variable<String>(movieJson);
    map['planned_date'] = Variable<String>(plannedDate);
    map['added_at'] = Variable<DateTime>(addedAt);
    map['watched'] = Variable<bool>(watched);
    if (!nullToAbsent || watchedAt != null) {
      map['watched_at'] = Variable<String>(watchedAt);
    }
    if (!nullToAbsent || rating != null) {
      map['rating'] = Variable<int>(rating);
    }
    map['note'] = Variable<String>(note);
    return map;
  }

  WatchItemsCompanion toCompanion(bool nullToAbsent) {
    return WatchItemsCompanion(
      movieId: Value(movieId),
      movieJson: Value(movieJson),
      plannedDate: Value(plannedDate),
      addedAt: Value(addedAt),
      watched: Value(watched),
      watchedAt: watchedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(watchedAt),
      rating: rating == null && nullToAbsent
          ? const Value.absent()
          : Value(rating),
      note: Value(note),
    );
  }

  factory WatchItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WatchItemRow(
      movieId: serializer.fromJson<String>(json['movieId']),
      movieJson: serializer.fromJson<String>(json['movieJson']),
      plannedDate: serializer.fromJson<String>(json['plannedDate']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
      watched: serializer.fromJson<bool>(json['watched']),
      watchedAt: serializer.fromJson<String?>(json['watchedAt']),
      rating: serializer.fromJson<int?>(json['rating']),
      note: serializer.fromJson<String>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'movieId': serializer.toJson<String>(movieId),
      'movieJson': serializer.toJson<String>(movieJson),
      'plannedDate': serializer.toJson<String>(plannedDate),
      'addedAt': serializer.toJson<DateTime>(addedAt),
      'watched': serializer.toJson<bool>(watched),
      'watchedAt': serializer.toJson<String?>(watchedAt),
      'rating': serializer.toJson<int?>(rating),
      'note': serializer.toJson<String>(note),
    };
  }

  WatchItemRow copyWith({
    String? movieId,
    String? movieJson,
    String? plannedDate,
    DateTime? addedAt,
    bool? watched,
    Value<String?> watchedAt = const Value.absent(),
    Value<int?> rating = const Value.absent(),
    String? note,
  }) => WatchItemRow(
    movieId: movieId ?? this.movieId,
    movieJson: movieJson ?? this.movieJson,
    plannedDate: plannedDate ?? this.plannedDate,
    addedAt: addedAt ?? this.addedAt,
    watched: watched ?? this.watched,
    watchedAt: watchedAt.present ? watchedAt.value : this.watchedAt,
    rating: rating.present ? rating.value : this.rating,
    note: note ?? this.note,
  );
  WatchItemRow copyWithCompanion(WatchItemsCompanion data) {
    return WatchItemRow(
      movieId: data.movieId.present ? data.movieId.value : this.movieId,
      movieJson: data.movieJson.present ? data.movieJson.value : this.movieJson,
      plannedDate: data.plannedDate.present
          ? data.plannedDate.value
          : this.plannedDate,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      watched: data.watched.present ? data.watched.value : this.watched,
      watchedAt: data.watchedAt.present ? data.watchedAt.value : this.watchedAt,
      rating: data.rating.present ? data.rating.value : this.rating,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WatchItemRow(')
          ..write('movieId: $movieId, ')
          ..write('movieJson: $movieJson, ')
          ..write('plannedDate: $plannedDate, ')
          ..write('addedAt: $addedAt, ')
          ..write('watched: $watched, ')
          ..write('watchedAt: $watchedAt, ')
          ..write('rating: $rating, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    movieId,
    movieJson,
    plannedDate,
    addedAt,
    watched,
    watchedAt,
    rating,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WatchItemRow &&
          other.movieId == this.movieId &&
          other.movieJson == this.movieJson &&
          other.plannedDate == this.plannedDate &&
          other.addedAt == this.addedAt &&
          other.watched == this.watched &&
          other.watchedAt == this.watchedAt &&
          other.rating == this.rating &&
          other.note == this.note);
}

class WatchItemsCompanion extends UpdateCompanion<WatchItemRow> {
  final Value<String> movieId;
  final Value<String> movieJson;
  final Value<String> plannedDate;
  final Value<DateTime> addedAt;
  final Value<bool> watched;
  final Value<String?> watchedAt;
  final Value<int?> rating;
  final Value<String> note;
  final Value<int> rowid;
  const WatchItemsCompanion({
    this.movieId = const Value.absent(),
    this.movieJson = const Value.absent(),
    this.plannedDate = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.watched = const Value.absent(),
    this.watchedAt = const Value.absent(),
    this.rating = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WatchItemsCompanion.insert({
    required String movieId,
    required String movieJson,
    required String plannedDate,
    required DateTime addedAt,
    this.watched = const Value.absent(),
    this.watchedAt = const Value.absent(),
    this.rating = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : movieId = Value(movieId),
       movieJson = Value(movieJson),
       plannedDate = Value(plannedDate),
       addedAt = Value(addedAt);
  static Insertable<WatchItemRow> custom({
    Expression<String>? movieId,
    Expression<String>? movieJson,
    Expression<String>? plannedDate,
    Expression<DateTime>? addedAt,
    Expression<bool>? watched,
    Expression<String>? watchedAt,
    Expression<int>? rating,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (movieId != null) 'movie_id': movieId,
      if (movieJson != null) 'movie_json': movieJson,
      if (plannedDate != null) 'planned_date': plannedDate,
      if (addedAt != null) 'added_at': addedAt,
      if (watched != null) 'watched': watched,
      if (watchedAt != null) 'watched_at': watchedAt,
      if (rating != null) 'rating': rating,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WatchItemsCompanion copyWith({
    Value<String>? movieId,
    Value<String>? movieJson,
    Value<String>? plannedDate,
    Value<DateTime>? addedAt,
    Value<bool>? watched,
    Value<String?>? watchedAt,
    Value<int?>? rating,
    Value<String>? note,
    Value<int>? rowid,
  }) {
    return WatchItemsCompanion(
      movieId: movieId ?? this.movieId,
      movieJson: movieJson ?? this.movieJson,
      plannedDate: plannedDate ?? this.plannedDate,
      addedAt: addedAt ?? this.addedAt,
      watched: watched ?? this.watched,
      watchedAt: watchedAt ?? this.watchedAt,
      rating: rating ?? this.rating,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (movieId.present) {
      map['movie_id'] = Variable<String>(movieId.value);
    }
    if (movieJson.present) {
      map['movie_json'] = Variable<String>(movieJson.value);
    }
    if (plannedDate.present) {
      map['planned_date'] = Variable<String>(plannedDate.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (watched.present) {
      map['watched'] = Variable<bool>(watched.value);
    }
    if (watchedAt.present) {
      map['watched_at'] = Variable<String>(watchedAt.value);
    }
    if (rating.present) {
      map['rating'] = Variable<int>(rating.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WatchItemsCompanion(')
          ..write('movieId: $movieId, ')
          ..write('movieJson: $movieJson, ')
          ..write('plannedDate: $plannedDate, ')
          ..write('addedAt: $addedAt, ')
          ..write('watched: $watched, ')
          ..write('watchedAt: $watchedAt, ')
          ..write('rating: $rating, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $WatchItemsTable watchItems = $WatchItemsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [watchItems];
}

typedef $$WatchItemsTableCreateCompanionBuilder =
    WatchItemsCompanion Function({
      required String movieId,
      required String movieJson,
      required String plannedDate,
      required DateTime addedAt,
      Value<bool> watched,
      Value<String?> watchedAt,
      Value<int?> rating,
      Value<String> note,
      Value<int> rowid,
    });
typedef $$WatchItemsTableUpdateCompanionBuilder =
    WatchItemsCompanion Function({
      Value<String> movieId,
      Value<String> movieJson,
      Value<String> plannedDate,
      Value<DateTime> addedAt,
      Value<bool> watched,
      Value<String?> watchedAt,
      Value<int?> rating,
      Value<String> note,
      Value<int> rowid,
    });

class $$WatchItemsTableFilterComposer
    extends Composer<_$AppDatabase, $WatchItemsTable> {
  $$WatchItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get movieId => $composableBuilder(
    column: $table.movieId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get movieJson => $composableBuilder(
    column: $table.movieJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plannedDate => $composableBuilder(
    column: $table.plannedDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get watched => $composableBuilder(
    column: $table.watched,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get watchedAt => $composableBuilder(
    column: $table.watchedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WatchItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $WatchItemsTable> {
  $$WatchItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get movieId => $composableBuilder(
    column: $table.movieId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get movieJson => $composableBuilder(
    column: $table.movieJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plannedDate => $composableBuilder(
    column: $table.plannedDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get watched => $composableBuilder(
    column: $table.watched,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get watchedAt => $composableBuilder(
    column: $table.watchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WatchItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WatchItemsTable> {
  $$WatchItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get movieId =>
      $composableBuilder(column: $table.movieId, builder: (column) => column);

  GeneratedColumn<String> get movieJson =>
      $composableBuilder(column: $table.movieJson, builder: (column) => column);

  GeneratedColumn<String> get plannedDate => $composableBuilder(
    column: $table.plannedDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<bool> get watched =>
      $composableBuilder(column: $table.watched, builder: (column) => column);

  GeneratedColumn<String> get watchedAt =>
      $composableBuilder(column: $table.watchedAt, builder: (column) => column);

  GeneratedColumn<int> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$WatchItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WatchItemsTable,
          WatchItemRow,
          $$WatchItemsTableFilterComposer,
          $$WatchItemsTableOrderingComposer,
          $$WatchItemsTableAnnotationComposer,
          $$WatchItemsTableCreateCompanionBuilder,
          $$WatchItemsTableUpdateCompanionBuilder,
          (
            WatchItemRow,
            BaseReferences<_$AppDatabase, $WatchItemsTable, WatchItemRow>,
          ),
          WatchItemRow,
          PrefetchHooks Function()
        > {
  $$WatchItemsTableTableManager(_$AppDatabase db, $WatchItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WatchItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WatchItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WatchItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> movieId = const Value.absent(),
                Value<String> movieJson = const Value.absent(),
                Value<String> plannedDate = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<bool> watched = const Value.absent(),
                Value<String?> watchedAt = const Value.absent(),
                Value<int?> rating = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WatchItemsCompanion(
                movieId: movieId,
                movieJson: movieJson,
                plannedDate: plannedDate,
                addedAt: addedAt,
                watched: watched,
                watchedAt: watchedAt,
                rating: rating,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String movieId,
                required String movieJson,
                required String plannedDate,
                required DateTime addedAt,
                Value<bool> watched = const Value.absent(),
                Value<String?> watchedAt = const Value.absent(),
                Value<int?> rating = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WatchItemsCompanion.insert(
                movieId: movieId,
                movieJson: movieJson,
                plannedDate: plannedDate,
                addedAt: addedAt,
                watched: watched,
                watchedAt: watchedAt,
                rating: rating,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WatchItemsTable, WatchItemRow>(table),
                  BaseReferences<_$AppDatabase, $WatchItemsTable, WatchItemRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WatchItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WatchItemsTable,
      WatchItemRow,
      $$WatchItemsTableFilterComposer,
      $$WatchItemsTableOrderingComposer,
      $$WatchItemsTableAnnotationComposer,
      $$WatchItemsTableCreateCompanionBuilder,
      $$WatchItemsTableUpdateCompanionBuilder,
      (
        WatchItemRow,
        BaseReferences<_$AppDatabase, $WatchItemsTable, WatchItemRow>,
      ),
      WatchItemRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$WatchItemsTableTableManager get watchItems =>
      $$WatchItemsTableTableManager(_db, _db.watchItems);
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $GameProgressTable extends GameProgress
    with TableInfo<$GameProgressTable, StoredProgress> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GameProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _gameIdMeta = const VerificationMeta('gameId');
  @override
  late final GeneratedColumn<String> gameId = GeneratedColumn<String>(
    'game_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<String> data = GeneratedColumn<String>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [gameId, data];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'game_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredProgress> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('game_id')) {
      context.handle(
        _gameIdMeta,
        gameId.isAcceptableOrUnknown(data['game_id']!, _gameIdMeta),
      );
    } else if (isInserting) {
      context.missing(_gameIdMeta);
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {gameId};
  @override
  StoredProgress map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredProgress(
      gameId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}game_id'],
      )!,
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data'],
      )!,
    );
  }

  @override
  $GameProgressTable createAlias(String alias) {
    return $GameProgressTable(attachedDatabase, alias);
  }
}

class StoredProgress extends DataClass implements Insertable<StoredProgress> {
  final String gameId;

  /// A JSON object.
  final String data;
  const StoredProgress({required this.gameId, required this.data});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['game_id'] = Variable<String>(gameId);
    map['data'] = Variable<String>(data);
    return map;
  }

  GameProgressCompanion toCompanion(bool nullToAbsent) {
    return GameProgressCompanion(gameId: Value(gameId), data: Value(data));
  }

  factory StoredProgress.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredProgress(
      gameId: serializer.fromJson<String>(json['gameId']),
      data: serializer.fromJson<String>(json['data']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'gameId': serializer.toJson<String>(gameId),
      'data': serializer.toJson<String>(data),
    };
  }

  StoredProgress copyWith({String? gameId, String? data}) =>
      StoredProgress(gameId: gameId ?? this.gameId, data: data ?? this.data);
  StoredProgress copyWithCompanion(GameProgressCompanion data) {
    return StoredProgress(
      gameId: data.gameId.present ? data.gameId.value : this.gameId,
      data: data.data.present ? data.data.value : this.data,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredProgress(')
          ..write('gameId: $gameId, ')
          ..write('data: $data')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(gameId, data);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredProgress &&
          other.gameId == this.gameId &&
          other.data == this.data);
}

class GameProgressCompanion extends UpdateCompanion<StoredProgress> {
  final Value<String> gameId;
  final Value<String> data;
  final Value<int> rowid;
  const GameProgressCompanion({
    this.gameId = const Value.absent(),
    this.data = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GameProgressCompanion.insert({
    required String gameId,
    required String data,
    this.rowid = const Value.absent(),
  }) : gameId = Value(gameId),
       data = Value(data);
  static Insertable<StoredProgress> custom({
    Expression<String>? gameId,
    Expression<String>? data,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (gameId != null) 'game_id': gameId,
      if (data != null) 'data': data,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GameProgressCompanion copyWith({
    Value<String>? gameId,
    Value<String>? data,
    Value<int>? rowid,
  }) {
    return GameProgressCompanion(
      gameId: gameId ?? this.gameId,
      data: data ?? this.data,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (gameId.present) {
      map['game_id'] = Variable<String>(gameId.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(data.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GameProgressCompanion(')
          ..write('gameId: $gameId, ')
          ..write('data: $data, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingScoresTable extends PendingScores
    with TableInfo<$PendingScoresTable, PendingScore> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingScoresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _gameIdMeta = const VerificationMeta('gameId');
  @override
  late final GeneratedColumn<String> gameId = GeneratedColumn<String>(
    'game_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelIdMeta = const VerificationMeta(
    'levelId',
  );
  @override
  late final GeneratedColumn<String> levelId = GeneratedColumn<String>(
    'level_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<int> score = GeneratedColumn<int>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _movesMeta = const VerificationMeta('moves');
  @override
  late final GeneratedColumn<int> moves = GeneratedColumn<int>(
    'moves',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elapsedUsMeta = const VerificationMeta(
    'elapsedUs',
  );
  @override
  late final GeneratedColumn<int> elapsedUs = GeneratedColumn<int>(
    'elapsed_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    gameId,
    levelId,
    score,
    moves,
    elapsedUs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_scores';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingScore> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('game_id')) {
      context.handle(
        _gameIdMeta,
        gameId.isAcceptableOrUnknown(data['game_id']!, _gameIdMeta),
      );
    } else if (isInserting) {
      context.missing(_gameIdMeta);
    }
    if (data.containsKey('level_id')) {
      context.handle(
        _levelIdMeta,
        levelId.isAcceptableOrUnknown(data['level_id']!, _levelIdMeta),
      );
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    } else if (isInserting) {
      context.missing(_scoreMeta);
    }
    if (data.containsKey('moves')) {
      context.handle(
        _movesMeta,
        moves.isAcceptableOrUnknown(data['moves']!, _movesMeta),
      );
    } else if (isInserting) {
      context.missing(_movesMeta);
    }
    if (data.containsKey('elapsed_us')) {
      context.handle(
        _elapsedUsMeta,
        elapsedUs.isAcceptableOrUnknown(data['elapsed_us']!, _elapsedUsMeta),
      );
    } else if (isInserting) {
      context.missing(_elapsedUsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PendingScore map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingScore(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      gameId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}game_id'],
      )!,
      levelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level_id'],
      ),
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score'],
      )!,
      moves: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}moves'],
      )!,
      elapsedUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}elapsed_us'],
      )!,
    );
  }

  @override
  $PendingScoresTable createAlias(String alias) {
    return $PendingScoresTable(attachedDatabase, alias);
  }
}

class PendingScore extends DataClass implements Insertable<PendingScore> {
  final int id;
  final String gameId;
  final String? levelId;
  final int score;
  final int moves;

  /// The game's duration in microseconds, so a [Duration] comes back exact.
  final int elapsedUs;
  const PendingScore({
    required this.id,
    required this.gameId,
    this.levelId,
    required this.score,
    required this.moves,
    required this.elapsedUs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['game_id'] = Variable<String>(gameId);
    if (!nullToAbsent || levelId != null) {
      map['level_id'] = Variable<String>(levelId);
    }
    map['score'] = Variable<int>(score);
    map['moves'] = Variable<int>(moves);
    map['elapsed_us'] = Variable<int>(elapsedUs);
    return map;
  }

  PendingScoresCompanion toCompanion(bool nullToAbsent) {
    return PendingScoresCompanion(
      id: Value(id),
      gameId: Value(gameId),
      levelId: levelId == null && nullToAbsent
          ? const Value.absent()
          : Value(levelId),
      score: Value(score),
      moves: Value(moves),
      elapsedUs: Value(elapsedUs),
    );
  }

  factory PendingScore.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingScore(
      id: serializer.fromJson<int>(json['id']),
      gameId: serializer.fromJson<String>(json['gameId']),
      levelId: serializer.fromJson<String?>(json['levelId']),
      score: serializer.fromJson<int>(json['score']),
      moves: serializer.fromJson<int>(json['moves']),
      elapsedUs: serializer.fromJson<int>(json['elapsedUs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'gameId': serializer.toJson<String>(gameId),
      'levelId': serializer.toJson<String?>(levelId),
      'score': serializer.toJson<int>(score),
      'moves': serializer.toJson<int>(moves),
      'elapsedUs': serializer.toJson<int>(elapsedUs),
    };
  }

  PendingScore copyWith({
    int? id,
    String? gameId,
    Value<String?> levelId = const Value.absent(),
    int? score,
    int? moves,
    int? elapsedUs,
  }) => PendingScore(
    id: id ?? this.id,
    gameId: gameId ?? this.gameId,
    levelId: levelId.present ? levelId.value : this.levelId,
    score: score ?? this.score,
    moves: moves ?? this.moves,
    elapsedUs: elapsedUs ?? this.elapsedUs,
  );
  PendingScore copyWithCompanion(PendingScoresCompanion data) {
    return PendingScore(
      id: data.id.present ? data.id.value : this.id,
      gameId: data.gameId.present ? data.gameId.value : this.gameId,
      levelId: data.levelId.present ? data.levelId.value : this.levelId,
      score: data.score.present ? data.score.value : this.score,
      moves: data.moves.present ? data.moves.value : this.moves,
      elapsedUs: data.elapsedUs.present ? data.elapsedUs.value : this.elapsedUs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingScore(')
          ..write('id: $id, ')
          ..write('gameId: $gameId, ')
          ..write('levelId: $levelId, ')
          ..write('score: $score, ')
          ..write('moves: $moves, ')
          ..write('elapsedUs: $elapsedUs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, gameId, levelId, score, moves, elapsedUs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingScore &&
          other.id == this.id &&
          other.gameId == this.gameId &&
          other.levelId == this.levelId &&
          other.score == this.score &&
          other.moves == this.moves &&
          other.elapsedUs == this.elapsedUs);
}

class PendingScoresCompanion extends UpdateCompanion<PendingScore> {
  final Value<int> id;
  final Value<String> gameId;
  final Value<String?> levelId;
  final Value<int> score;
  final Value<int> moves;
  final Value<int> elapsedUs;
  const PendingScoresCompanion({
    this.id = const Value.absent(),
    this.gameId = const Value.absent(),
    this.levelId = const Value.absent(),
    this.score = const Value.absent(),
    this.moves = const Value.absent(),
    this.elapsedUs = const Value.absent(),
  });
  PendingScoresCompanion.insert({
    this.id = const Value.absent(),
    required String gameId,
    this.levelId = const Value.absent(),
    required int score,
    required int moves,
    required int elapsedUs,
  }) : gameId = Value(gameId),
       score = Value(score),
       moves = Value(moves),
       elapsedUs = Value(elapsedUs);
  static Insertable<PendingScore> custom({
    Expression<int>? id,
    Expression<String>? gameId,
    Expression<String>? levelId,
    Expression<int>? score,
    Expression<int>? moves,
    Expression<int>? elapsedUs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (gameId != null) 'game_id': gameId,
      if (levelId != null) 'level_id': levelId,
      if (score != null) 'score': score,
      if (moves != null) 'moves': moves,
      if (elapsedUs != null) 'elapsed_us': elapsedUs,
    });
  }

  PendingScoresCompanion copyWith({
    Value<int>? id,
    Value<String>? gameId,
    Value<String?>? levelId,
    Value<int>? score,
    Value<int>? moves,
    Value<int>? elapsedUs,
  }) {
    return PendingScoresCompanion(
      id: id ?? this.id,
      gameId: gameId ?? this.gameId,
      levelId: levelId ?? this.levelId,
      score: score ?? this.score,
      moves: moves ?? this.moves,
      elapsedUs: elapsedUs ?? this.elapsedUs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (gameId.present) {
      map['game_id'] = Variable<String>(gameId.value);
    }
    if (levelId.present) {
      map['level_id'] = Variable<String>(levelId.value);
    }
    if (score.present) {
      map['score'] = Variable<int>(score.value);
    }
    if (moves.present) {
      map['moves'] = Variable<int>(moves.value);
    }
    if (elapsedUs.present) {
      map['elapsed_us'] = Variable<int>(elapsedUs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingScoresCompanion(')
          ..write('id: $id, ')
          ..write('gameId: $gameId, ')
          ..write('levelId: $levelId, ')
          ..write('score: $score, ')
          ..write('moves: $moves, ')
          ..write('elapsedUs: $elapsedUs')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $GameProgressTable gameProgress = $GameProgressTable(this);
  late final $PendingScoresTable pendingScores = $PendingScoresTable(this);
  late final Index pendingScoresByGame = Index(
    'pending_scores_by_game',
    'CREATE INDEX pending_scores_by_game ON pending_scores (game_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    gameProgress,
    pendingScores,
    pendingScoresByGame,
  ];
}

typedef $$GameProgressTableCreateCompanionBuilder =
    GameProgressCompanion Function({
      required String gameId,
      required String data,
      Value<int> rowid,
    });
typedef $$GameProgressTableUpdateCompanionBuilder =
    GameProgressCompanion Function({
      Value<String> gameId,
      Value<String> data,
      Value<int> rowid,
    });

class $$GameProgressTableFilterComposer
    extends Composer<_$AppDatabase, $GameProgressTable> {
  $$GameProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GameProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $GameProgressTable> {
  $$GameProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GameProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $GameProgressTable> {
  $$GameProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get gameId =>
      $composableBuilder(column: $table.gameId, builder: (column) => column);

  GeneratedColumn<String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);
}

class $$GameProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GameProgressTable,
          StoredProgress,
          $$GameProgressTableFilterComposer,
          $$GameProgressTableOrderingComposer,
          $$GameProgressTableAnnotationComposer,
          $$GameProgressTableCreateCompanionBuilder,
          $$GameProgressTableUpdateCompanionBuilder,
          (
            StoredProgress,
            BaseReferences<_$AppDatabase, $GameProgressTable, StoredProgress>,
          ),
          StoredProgress,
          PrefetchHooks Function()
        > {
  $$GameProgressTableTableManager(_$AppDatabase db, $GameProgressTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GameProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GameProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GameProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> gameId = const Value.absent(),
            Value<String> data = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => GameProgressCompanion(gameId: gameId, data: data, rowid: rowid),
          createCompanionCallback:
              ({
                required String gameId,
                required String data,
                Value<int> rowid = const Value.absent(),
              }) => GameProgressCompanion.insert(
                gameId: gameId,
                data: data,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GameProgressTable, StoredProgress>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $GameProgressTable,
                    StoredProgress
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GameProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GameProgressTable,
      StoredProgress,
      $$GameProgressTableFilterComposer,
      $$GameProgressTableOrderingComposer,
      $$GameProgressTableAnnotationComposer,
      $$GameProgressTableCreateCompanionBuilder,
      $$GameProgressTableUpdateCompanionBuilder,
      (
        StoredProgress,
        BaseReferences<_$AppDatabase, $GameProgressTable, StoredProgress>,
      ),
      StoredProgress,
      PrefetchHooks Function()
    >;
typedef $$PendingScoresTableCreateCompanionBuilder =
    PendingScoresCompanion Function({
      Value<int> id,
      required String gameId,
      Value<String?> levelId,
      required int score,
      required int moves,
      required int elapsedUs,
    });
typedef $$PendingScoresTableUpdateCompanionBuilder =
    PendingScoresCompanion Function({
      Value<int> id,
      Value<String> gameId,
      Value<String?> levelId,
      Value<int> score,
      Value<int> moves,
      Value<int> elapsedUs,
    });

class $$PendingScoresTableFilterComposer
    extends Composer<_$AppDatabase, $PendingScoresTable> {
  $$PendingScoresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get levelId => $composableBuilder(
    column: $table.levelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get moves => $composableBuilder(
    column: $table.moves,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get elapsedUs => $composableBuilder(
    column: $table.elapsedUs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingScoresTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingScoresTable> {
  $$PendingScoresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get levelId => $composableBuilder(
    column: $table.levelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get moves => $composableBuilder(
    column: $table.moves,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get elapsedUs => $composableBuilder(
    column: $table.elapsedUs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingScoresTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingScoresTable> {
  $$PendingScoresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get gameId =>
      $composableBuilder(column: $table.gameId, builder: (column) => column);

  GeneratedColumn<String> get levelId =>
      $composableBuilder(column: $table.levelId, builder: (column) => column);

  GeneratedColumn<int> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<int> get moves =>
      $composableBuilder(column: $table.moves, builder: (column) => column);

  GeneratedColumn<int> get elapsedUs =>
      $composableBuilder(column: $table.elapsedUs, builder: (column) => column);
}

class $$PendingScoresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PendingScoresTable,
          PendingScore,
          $$PendingScoresTableFilterComposer,
          $$PendingScoresTableOrderingComposer,
          $$PendingScoresTableAnnotationComposer,
          $$PendingScoresTableCreateCompanionBuilder,
          $$PendingScoresTableUpdateCompanionBuilder,
          (
            PendingScore,
            BaseReferences<_$AppDatabase, $PendingScoresTable, PendingScore>,
          ),
          PendingScore,
          PrefetchHooks Function()
        > {
  $$PendingScoresTableTableManager(_$AppDatabase db, $PendingScoresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingScoresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingScoresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingScoresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> gameId = const Value.absent(),
                Value<String?> levelId = const Value.absent(),
                Value<int> score = const Value.absent(),
                Value<int> moves = const Value.absent(),
                Value<int> elapsedUs = const Value.absent(),
              }) => PendingScoresCompanion(
                id: id,
                gameId: gameId,
                levelId: levelId,
                score: score,
                moves: moves,
                elapsedUs: elapsedUs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String gameId,
                Value<String?> levelId = const Value.absent(),
                required int score,
                required int moves,
                required int elapsedUs,
              }) => PendingScoresCompanion.insert(
                id: id,
                gameId: gameId,
                levelId: levelId,
                score: score,
                moves: moves,
                elapsedUs: elapsedUs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PendingScoresTable, PendingScore>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PendingScoresTable,
                    PendingScore
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingScoresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PendingScoresTable,
      PendingScore,
      $$PendingScoresTableFilterComposer,
      $$PendingScoresTableOrderingComposer,
      $$PendingScoresTableAnnotationComposer,
      $$PendingScoresTableCreateCompanionBuilder,
      $$PendingScoresTableUpdateCompanionBuilder,
      (
        PendingScore,
        BaseReferences<_$AppDatabase, $PendingScoresTable, PendingScore>,
      ),
      PendingScore,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$GameProgressTableTableManager get gameProgress =>
      $$GameProgressTableTableManager(_db, _db.gameProgress);
  $$PendingScoresTableTableManager get pendingScores =>
      $$PendingScoresTableTableManager(_db, _db.pendingScores);
}

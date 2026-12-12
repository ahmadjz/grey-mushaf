import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'app_updates.dart';
import 'bookmarks.dart';
import 'reader_settings.dart';
import 'sync_local.dart';
import 'wird_data.dart';
import 'word_marks.dart';

import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

typedef WordState = ({bool black, int count});
typedef _WordProjection = ({bool black, int count, String uuid});
typedef _MarkProjection = ({WordMarks marks, Map<MarkKind, String> winners});

/// The exact held winners and queued actions at one button press.
class ClearMarksSnapshot {
  ClearMarksSnapshot(this.at, Iterable<String> ids)
    : ids = Set.unmodifiable(ids);
  final int at;
  final Set<String> ids;
}

const greyWord = (black: false, count: 0);
String wordKey(String location) => 'qul-v4-hafs:$location';

class WordAction {
  WordAction(this.key, this.black, {int? createdAt})
    : uuid = const Uuid().v4(),
      createdAt = createdAt ?? DateTime.now().toUtc().millisecondsSinceEpoch;
  final String key;
  final bool black;
  final String uuid;
  final int createdAt;
}

final _wordKeyPattern = RegExp(r'^qul-v4-hafs:\d{1,3}:\d{1,3}:\d{1,3}$');

abstract class RevealStore {
  WordState state(String key);
  Future<void> save(WordAction action);
  WordMarks marks(String key);
  Future<void> saveMark(MarkAction action);

  /// Capture held winning action IDs synchronously, plus queued action IDs.
  ClearMarksSnapshot captureMarks({
    Iterable<String> pending = const [],
    int? at,
  });

  /// Remove only components whose current winning ID belongs to [snapshot].
  /// Null keys include all words. An omitted snapshot captures this API call.
  Future<void> clearMarks(Set<String>? keys, {ClearMarksSnapshot? snapshot});
}

const _styles = "'singleLine','doubleLine','rectangle','circle'";
const _colors = "'red','blue','green','orange','purple','black'";
const _markCheck =
    '''CHECK ((style IS NULL AND color IS NULL) OR (style IS NOT NULL AND color IS NOT NULL
    AND color IN ($_colors)
    AND ((kind = 'line' AND style IN ('singleLine','doubleLine'))
      OR (kind = 'shape' AND style IN ('rectangle','circle')))))''';

Future<void> _createMarkTables(DatabaseExecutor db) async {
  await db.execute('''CREATE TABLE mark_actions (
    local_seq INTEGER PRIMARY KEY AUTOINCREMENT,
    action_uuid TEXT UNIQUE NOT NULL, device_id TEXT NOT NULL,
    created_at INTEGER NOT NULL, word_key TEXT NOT NULL,
    kind TEXT NOT NULL CHECK(kind IN ('line','shape')),
    style TEXT CHECK(style IS NULL OR style IN ($_styles)), color TEXT,
    $_markCheck)''');
  await db.execute(
    'CREATE INDEX mark_actions_by_word ON mark_actions(word_key)',
  );
  await db.execute('''CREATE TABLE word_marks (
    word_key TEXT NOT NULL,
    kind TEXT NOT NULL CHECK(kind IN ('line','shape')),
    style TEXT, color TEXT,
    last_action_uuid TEXT NOT NULL REFERENCES mark_actions(action_uuid),
    PRIMARY KEY (word_key, kind),
    $_markCheck)''');
}

Future<void> _createBookmarkTables(DatabaseExecutor db) async {
  await db.execute('''CREATE TABLE bookmark_actions (
    local_seq INTEGER PRIMARY KEY AUTOINCREMENT,
    action_uuid TEXT UNIQUE NOT NULL, device_id TEXT NOT NULL,
    created_at INTEGER NOT NULL,
    page INTEGER NOT NULL CHECK(page BETWEEN 1 AND 604),
    saved INTEGER NOT NULL CHECK(saved IN (0,1)))''');
  await db.execute(
    '''CREATE TABLE bookmarks (
    page INTEGER PRIMARY KEY NOT NULL CHECK(page BETWEEN 1 AND 604),
    saved INTEGER NOT NULL CHECK(saved IN (0,1)),
    saved_at INTEGER NOT NULL,
    last_action_uuid TEXT NOT NULL REFERENCES bookmark_actions(action_uuid))''',
  );
}

Future<void> _createWirdTables(DatabaseExecutor db) async {
  for (final (actions, projection, daily) in [
    ('plan_actions', 'plans', false),
    ('day_log_actions', 'day_logs', true),
  ]) {
    final kinds = daily
        ? "'review','hifz','recent','quick'"
        : "'review','hifz','quick'";
    await db.execute('''CREATE TABLE $actions (
      local_seq INTEGER PRIMARY KEY AUTOINCREMENT,
      action_uuid TEXT UNIQUE NOT NULL, device_id TEXT NOT NULL,
      created_at INTEGER NOT NULL,
      kind TEXT NOT NULL CHECK(kind IN ($kinds)),
      ${daily ? 'date TEXT NOT NULL,' : ''}
      data TEXT NOT NULL)''');
    await db.execute('''CREATE TABLE $projection (
      kind TEXT NOT NULL CHECK(kind IN ($kinds)),
      ${daily ? 'date TEXT NOT NULL,' : ''}
      data TEXT NOT NULL,
      last_action_uuid TEXT NOT NULL REFERENCES $actions(action_uuid),
      PRIMARY KEY (${daily ? 'kind, date' : 'kind'}))''');
  }
}

// Rebuild children before parents inside onUpgrade's transaction, with FKs on.
Future<void> _upgradeWirdTables(DatabaseExecutor db) async {
  const tables = ['plan_actions', 'plans', 'day_log_actions', 'day_logs'];
  final sequences = await db.rawQuery(
    "SELECT name, seq FROM sqlite_sequence WHERE name IN ('plan_actions','day_log_actions')",
  );
  for (final table in tables) {
    await db.execute('CREATE TEMP TABLE backup_$table AS SELECT * FROM $table');
  }
  for (final table in [
    'plans',
    'day_logs',
    'plan_actions',
    'day_log_actions',
  ]) {
    await db.execute('DROP TABLE $table');
  }
  await _createWirdTables(db);
  for (final table in tables) {
    await db.execute('INSERT INTO $table SELECT * FROM backup_$table');
    await db.execute('DROP TABLE backup_$table');
  }
  // AUTOINCREMENT may be above the largest surviving action after prior deletes.
  for (final row in sequences) {
    await db.rawUpdate('UPDATE sqlite_sequence SET seq = ? WHERE name = ?', [
      row['seq'],
      row['name'],
    ]);
  }
}

// Pre-v4 word actions have no time row and sort by local_seq, before any timed action.
Future<void> _createSyncTables(DatabaseExecutor db) async {
  await db.execute('''CREATE TABLE word_action_times (
    action_uuid TEXT PRIMARY KEY NOT NULL REFERENCES word_actions(action_uuid),
    created_at INTEGER NOT NULL)''');
  await db.execute(
    'CREATE TABLE uploaded_actions (action_uuid TEXT PRIMARY KEY NOT NULL)',
  );
}

const _wordTime = 'COALESCE(t.created_at, w.local_seq)';
const _wordActionsTimed =
    'word_actions w LEFT JOIN word_action_times t ON t.action_uuid = w.action_uuid';
String _notUploaded(String alias) =>
    'NOT EXISTS (SELECT 1 FROM uploaded_actions u WHERE u.action_uuid = $alias.action_uuid)';
const _syncPrefix = 'sync_';

/// SQLite owns state; this map is only its committed rendering projection.
class SqliteRevealStore
    implements
        RevealStore,
        ReaderSettings,
        ToolbarSettings,
        NavigationStore,
        SyncLocal,
        UpdateOffers {
  SqliteRevealStore._(
    this._db,
    this.deviceId,
    this._states,
    this._marks,
    this._toolbar,
    this._greyLevel,
    this._darkLevel,
    this._arrowsShown,
    this._arrowSpots,
    this._lastPage,
    this._bookmarks,
    this._blackWhite,
    this._darkMode,
    this._sync,
    this._arrowSize,
    this._pageEdges,
  );
  bool _darkMode;
  @override
  bool get darkMode => _darkMode;
  @override
  Future<void> saveDarkMode(bool dark) async {
    await _db.insert('local_metadata', {
      'key': 'reader_dark_mode',
      'value': dark ? '1' : '0',
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    _darkMode = dark;
  }

  bool? _blackWhite;
  final Map<String, String> _sync;
  final _remoteChanges = StreamController<SyncChange>.broadcast();
  final _localChanges = StreamController<void>.broadcast();

  @override
  bool? get blackWhite => _blackWhite;

  @override
  Future<void> saveBlackWhite(bool on) async {
    await _db.insert('local_metadata', {
      'key': _blackWhiteKey,
      'value': on ? '1' : '0',
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    _blackWhite = on;
  }

  static const _blackWhiteKey = 'reader_black_white';

  double? _arrowSize;
  @override
  double? get arrowSize => _arrowSize;

  @override
  Future<void> saveArrowSize(double size) async {
    if (_validArrowSize(size) == null) {
      throw RangeError(
        'Arrow size $size is outside $minArrowSize..$maxArrowSize',
      );
    }
    await _db.insert('local_metadata', {
      'key': _arrowSizeKey,
      'value': '$size',
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    _arrowSize = size;
  }

  static const _arrowSizeKey = 'reader_arrow_size';
  static double? _validArrowSize(double? size) =>
      size != null && size >= minArrowSize && size <= maxArrowSize
      ? size
      : null;

  bool _pageEdges;
  @override
  bool get pageEdges => _pageEdges;

  @override
  Future<void> savePageEdges(bool on) async {
    await _db.insert('local_metadata', {
      'key': _pageEdgesKey,
      'value': on ? '1' : '0',
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    _pageEdges = on;
  }

  static const _pageEdgesKey = 'reader_page_edges';

  static Future<String?> _setting(Database db, String key) async =>
      (await db.query(
            'local_metadata',
            where: 'key = ?',
            whereArgs: [key],
          )).firstOrNull?['value']
          as String?;
  int _lastPage;
  final Map<int, int> _bookmarks;

  @override
  int get lastPage => _lastPage;

  @override
  Future<void> saveLastPage(int page) async {
    if (page < 1 || page > 604) throw RangeError.range(page, 1, 604, 'page');
    await _db.insert('local_metadata', {
      'key': _lastPageKey,
      'value': '$page',
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    _lastPage = page;
  }

  static const _lastPageKey = 'reader_last_page';

  @override
  Future<String?> offeredUpdateVersion() async =>
      (await _db.query(
            'local_metadata',
            where: 'key = ?',
            whereArgs: [_offeredUpdateKey],
          )).firstOrNull?['value']
          as String?;

  @override
  Future<void> saveOfferedUpdateVersion(String version) => _db.insert(
    'local_metadata',
    {'key': _offeredUpdateKey, 'value': version},
    conflictAlgorithm: ConflictAlgorithm.replace,
  );

  static const _offeredUpdateKey = 'update_offered_version';

  @override
  Map<int, int> get bookmarkSavedAt => Map.unmodifiable(_bookmarks);

  // A removal keeps its row (saved = 0) so sync knows the latest action.
  @override
  Future<void> saveBookmarks(List<BookmarkAction> actions) async {
    final committed = await _db.transaction((txn) async {
      final changes = <int, int?>{};
      for (final action in actions) {
        if (await _known(txn, 'bookmark_actions', action.uuid)) continue;
        final at = _after(
          await _latest(
            txn,
            'SELECT MAX(created_at) AS latest FROM bookmark_actions WHERE device_id = ?',
            [deviceId],
          ),
          action.createdAt,
        );
        await txn.insert('bookmark_actions', {
          'action_uuid': action.uuid,
          'device_id': deviceId,
          'created_at': at,
          'page': action.page,
          'saved': action.saved ? 1 : 0,
        });
        changes[action.page] = await _settleBookmark(txn, action.page);
      }
      return changes;
    });
    _applyBookmarks(committed);
    if (committed.isNotEmpty) _localChanges.add(null);
  }

  void _applyBookmarks(Map<int, int?> changes) => changes.forEach((page, at) {
    if (at == null) {
      _bookmarks.remove(page);
    } else {
      _bookmarks[page] = at;
    }
  });

  static Future<bool> _known(
    DatabaseExecutor txn,
    String table,
    String uuid,
  ) async => (await txn.query(
    table,
    columns: ['action_uuid'],
    where: 'action_uuid = ?',
    whereArgs: [uuid],
  )).isNotEmpty;

  static Future<int?> _latest(
    DatabaseExecutor txn,
    String sql,
    List<Object?> args,
  ) async => (await txn.rawQuery(sql, args)).single['latest'] as int?;

  // This device's actions keep their order even when its clock steps back.
  static int _after(int? latest, int createdAt) =>
      latest != null && latest >= createdAt ? latest + 1 : createdAt;

  static Future<int?> _settleBookmark(DatabaseExecutor txn, int page) async {
    final winner = (await txn.query(
      'bookmark_actions',
      where: 'page = ?',
      whereArgs: [page],
      orderBy: 'created_at DESC, action_uuid DESC',
      limit: 1,
    )).single;
    final saved = winner['saved'] == 1;
    final at = winner['created_at'] as int;
    await txn.insert('bookmarks', {
      'page': page,
      'saved': saved ? 1 : 0,
      'saved_at': at,
      'last_action_uuid': winner['action_uuid'],
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    return saved ? at : null;
  }

  bool _arrowsShown;
  final Map<String, Offset> _arrowSpots;
  final Map<String, _MarkProjection> _marks;
  ToolbarPrefs _toolbar;
  @override
  ToolbarPrefs get toolbar => _toolbar;

  @override
  Future<void> saveToolbar(ToolbarPrefs prefs) async {
    await _db.insert('local_metadata', {
      'key': _toolbarKey,
      'value': prefs.encode(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    _toolbar = prefs;
  }

  static const _toolbarKey = 'reader_toolbar';
  @override
  bool get arrowsShown => _arrowsShown;
  @override
  Map<String, Offset> get arrowSpots => Map.unmodifiable(_arrowSpots);

  @override
  Future<void> saveArrowsShown(bool shown) async {
    await _db.insert('local_metadata', {
      'key': 'reader_arrows_shown',
      'value': shown ? '1' : '0',
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    _arrowsShown = shown;
  }

  @override
  Future<void> saveArrowSpot(String key, Offset spot) async {
    if (!_onScreen(spot.dx) || !_onScreen(spot.dy)) {
      throw RangeError('Arrow spot $spot is outside the screen');
    }
    await _db.insert('local_metadata', {
      'key': '$_arrowSpotPrefix$key',
      'value': '${spot.dx},${spot.dy}',
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    _arrowSpots[key] = spot;
  }

  static const _arrowSpotPrefix = 'reader_arrow_spot_';
  static bool _onScreen(double fraction) => fraction >= 0 && fraction <= 1;

  int _greyLevel;
  int _darkLevel;
  @override
  int get darkLevel => _darkLevel;

  @override
  Future<void> saveDarkLevel(int level) async {
    if (level < 0 || level > 255) throw RangeError.range(level, 0, 255);
    await _db.insert('local_metadata', {
      'key': 'reader_dark_level',
      'value': '$level',
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    _darkLevel = level;
  }

  @override
  int get greyLevel => _greyLevel;

  @override
  Future<void> saveGreyLevel(int level) async {
    if (level < 0 || level > 255) throw RangeError.range(level, 0, 255);
    await _db.insert('local_metadata', {
      'key': 'reader_grey_level',
      'value': '$level',
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    _greyLevel = level;
  }

  final Database _db;
  @override
  final String deviceId;
  final Map<String, _WordProjection> _states;

  static Future<SqliteRevealStore> open({String? databasePath}) async {
    final db = await openDatabase(
      databasePath ?? path.join(await getDatabasesPath(), 'reveals.db'),
      version: 6,
      onDowngrade: (db, oldVersion, newVersion) {
        throw StateError(
          'Database version $oldVersion is newer than supported version $newVersion. '
          'Use a newer app to open this data.',
        );
      },
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE local_metadata (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
        );
        await db.execute(
          '''CREATE TABLE word_actions (
          local_seq INTEGER PRIMARY KEY AUTOINCREMENT,
          action_uuid TEXT UNIQUE NOT NULL, device_id TEXT NOT NULL,
          word_key TEXT NOT NULL, target_black INTEGER NOT NULL CHECK(target_black IN (0,1)))''',
        );
        await db.execute(
          'CREATE INDEX actions_by_word ON word_actions(word_key)',
        );
        await db.execute(
          '''CREATE TABLE reveal_events (
          action_uuid TEXT PRIMARY KEY NOT NULL REFERENCES word_actions(action_uuid))''',
        );
        await db.execute(
          '''CREATE TABLE word_state (
          word_key TEXT PRIMARY KEY NOT NULL,
          is_black INTEGER NOT NULL CHECK(is_black IN (0,1)),
          reveal_count INTEGER NOT NULL CHECK(reveal_count >= 0),
          last_action_uuid TEXT NOT NULL REFERENCES word_actions(action_uuid))''',
        );
        await db.insert('local_metadata', {
          'key': 'device_id',
          'value': const Uuid().v4(),
        });
        await db.insert('local_metadata', {
          'key': 'identity_version',
          'value': 'qul-v4-hafs:1',
        });
        await _createMarkTables(db);
        await _createBookmarkTables(db);
        await _createSyncTables(db);
        await _createWirdTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) await _createMarkTables(db);
        if (oldVersion < 3) await _createBookmarkTables(db);
        if (oldVersion < 4) await _createSyncTables(db);
        if (oldVersion < 5) {
          await _createWirdTables(db);
        } else if (oldVersion < 6) {
          await _upgradeWirdTables(db);
        }
      },
    );
    try {
      final device =
          (await db.query(
                'local_metadata',
                where: 'key = ?',
                whereArgs: ['device_id'],
              )).single['value']
              as String;
      final states = <String, _WordProjection>{};
      for (final row in await db.query('word_state')) {
        states[row['word_key'] as String] = _decode(row);
      }
      final setting = await db.query(
        'local_metadata',
        where: 'key = ?',
        whereArgs: ['reader_grey_level'],
      );
      final parsed = setting.isEmpty
          ? null
          : int.tryParse(setting.single['value'] as String);
      final grey = parsed != null && parsed >= 0 && parsed <= 255
          ? parsed
          : 176;
      final darkSetting = await db.query(
        'local_metadata',
        where: 'key = ?',
        whereArgs: ['reader_dark_level'],
      );
      final darkParsed = darkSetting.isEmpty
          ? null
          : int.tryParse(darkSetting.single['value'] as String);
      final dark = darkParsed != null && darkParsed >= 0 && darkParsed <= 255
          ? darkParsed
          : 80;
      final arrowsShown =
          (await db.query(
            'local_metadata',
            where: 'key = ?',
            whereArgs: ['reader_arrows_shown'],
          )).firstOrNull?['value'] !=
          '0';
      final spots = <String, Offset>{};
      for (final row in await db.query(
        'local_metadata',
        where: 'key LIKE ?',
        whereArgs: ['$_arrowSpotPrefix%'],
      )) {
        final parts = (row['value'] as String).split(',');
        final x = parts.length == 2 ? double.tryParse(parts[0]) : null;
        final y = parts.length == 2 ? double.tryParse(parts[1]) : null;
        if (x == null || y == null || !_onScreen(x) || !_onScreen(y)) {
          continue;
        }
        spots[(row['key'] as String).substring(_arrowSpotPrefix.length)] =
            Offset(x, y);
      }
      final marks = <String, _MarkProjection>{};
      for (final row in await db.query(
        'word_marks',
        where: 'style IS NOT NULL',
      )) {
        final key = row['word_key'] as String;
        final kind = MarkKind.values.byName(row['kind'] as String);
        marks[key] = (
          marks: (marks[key]?.marks ?? noMarks).withMark(
            kind,
            _decodeMark(row),
          ),
          winners: {
            ...?marks[key]?.winners,
            kind: row['last_action_uuid'] as String,
          },
        );
      }
      final toolbar = ToolbarPrefs.decode(
        (await db.query(
              'local_metadata',
              where: 'key = ?',
              whereArgs: [_toolbarKey],
            )).firstOrNull?['value']
            as String?,
      );
      final lastPage = int.tryParse(
        (await db.query(
                  'local_metadata',
                  where: 'key = ?',
                  whereArgs: [_lastPageKey],
                )).firstOrNull?['value']
                as String? ??
            '',
      );
      final bookmarks = {
        for (final row in await db.query('bookmarks', where: 'saved = 1'))
          row['page'] as int: row['saved_at'] as int,
      };
      final arrowSize = _validArrowSize(
        double.tryParse(await _setting(db, _arrowSizeKey) ?? ''),
      );
      final pageEdges = await _setting(db, _pageEdgesKey) == '1';
      return SqliteRevealStore._(
        db,
        device,
        states,
        marks,
        toolbar,
        grey,
        dark,
        arrowsShown,
        spots,
        lastPage != null && lastPage >= 1 && lastPage <= 604 ? lastPage : 1,
        bookmarks,
        switch ((await db.query(
          'local_metadata',
          where: 'key = ?',
          whereArgs: [_blackWhiteKey],
        )).firstOrNull?['value']) {
          '1' => true,
          '0' => false,
          _ => null,
        },
        (await db.query(
              'local_metadata',
              where: 'key = ?',
              whereArgs: ['reader_dark_mode'],
            )).firstOrNull?['value'] ==
            '1',
        {
          for (final row in await db.query(
            'local_metadata',
            where: 'key LIKE ?',
            whereArgs: ['$_syncPrefix%'],
          ))
            (row['key'] as String).substring(_syncPrefix.length):
                row['value'] as String,
        },
        arrowSize,
        pageEdges,
      );
    } catch (_) {
      await db.close();
      rethrow;
    }
  }

  static _WordProjection _decode(Map<String, Object?> row) => (
    black: row['is_black'] == 1,
    count: row['reveal_count'] as int,
    uuid: row['last_action_uuid'] as String,
  );

  static Mark? _decodeMark(Map<String, Object?> row) => row['style'] == null
      ? null
      : (
          style: MarkStyle.values.byName(row['style'] as String),
          color: MarkColor.values.byName(row['color'] as String),
        );

  @override
  WordState state(String key) {
    final value = _states[key];
    return value == null ? greyWord : (black: value.black, count: value.count);
  }

  @override
  WordMarks marks(String key) => _marks[key]?.marks ?? noMarks;

  // A removal keeps its row (null style) so sync knows the latest action.
  @override
  Future<void> saveMark(MarkAction action) async {
    final committed = await _db.transaction((txn) async {
      if (await _known(txn, 'mark_actions', action.uuid)) return null;
      final at = _after(
        await _latest(
          txn,
          'SELECT MAX(created_at) AS latest FROM mark_actions WHERE word_key = ? AND kind = ? AND device_id = ?',
          [action.key, action.kind.name, deviceId],
        ),
        action.createdAt,
      );
      await txn.insert('mark_actions', {
        'action_uuid': action.uuid,
        'device_id': deviceId,
        'created_at': at,
        'word_key': action.key,
        'kind': action.kind.name,
        'style': action.mark?.style.name,
        'color': action.mark?.color.name,
      });
      await _settleMark(txn, action.key, action.kind);
      return _readMarks(txn, action.key);
    });
    if (committed == null) return;
    _applyMarks(action.key, committed);
    _localChanges.add(null);
  }

  void _applyMarks(String key, _MarkProjection projection) {
    if (projection.marks.isEmpty) {
      _marks.remove(key);
    } else {
      _marks[key] = projection;
    }
  }

  static Future<_MarkProjection> _readMarks(
    DatabaseExecutor txn,
    String key,
  ) async {
    var marks = noMarks;
    final winners = <MarkKind, String>{};
    for (final row in await txn.query(
      'word_marks',
      where: 'word_key = ?',
      whereArgs: [key],
    )) {
      final kind = MarkKind.values.byName(row['kind'] as String);
      final mark = _decodeMark(row);
      marks = marks.withMark(kind, mark);
      if (mark != null) winners[kind] = row['last_action_uuid'] as String;
    }
    return (marks: marks, winners: winners);
  }

  static Future<void> _settleMark(
    DatabaseExecutor txn,
    String key,
    MarkKind kind,
  ) async {
    final winner = (await txn.query(
      'mark_actions',
      where: 'word_key = ? AND kind = ?',
      whereArgs: [key, kind.name],
      orderBy: 'created_at DESC, action_uuid DESC',
      limit: 1,
    )).single;
    await txn.insert('word_marks', {
      'word_key': key,
      'kind': kind.name,
      'style': winner['style'],
      'color': winner['color'],
      'last_action_uuid': winner['action_uuid'],
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> save(WordAction action) async {
    final committed = await _db.transaction((txn) async {
      if (await _known(txn, 'word_actions', action.uuid)) return null;
      final before = await _readWord(txn, action.key);
      final at = _after(
        await _latest(
          txn,
          'SELECT MAX($_wordTime) AS latest FROM $_wordActionsTimed WHERE w.word_key = ? AND w.device_id = ?',
          [action.key, deviceId],
        ),
        action.createdAt,
      );
      await txn.insert('word_actions', {
        'action_uuid': action.uuid,
        'device_id': deviceId,
        'word_key': action.key,
        'target_black': action.black ? 1 : 0,
      });
      await txn.insert('word_action_times', {
        'action_uuid': action.uuid,
        'created_at': at,
      });
      final wins =
          (await _wordWinner(txn, action.key))['action_uuid'] == action.uuid;
      if (wins && action.black && !(before?.black ?? false)) {
        await txn.insert('reveal_events', {'action_uuid': action.uuid});
      }
      return _settleWord(txn, action.key, exists: before != null);
    });
    if (committed == null) return;
    _states[action.key] = committed;
    _localChanges.add(null);
  }

  @override
  ClearMarksSnapshot captureMarks({
    Iterable<String> pending = const [],
    int? at,
  }) =>
      ClearMarksSnapshot(at ?? DateTime.now().toUtc().millisecondsSinceEpoch, [
        for (final value in _states.values)
          if (value.black) value.uuid,
        for (final value in _marks.values) ...value.winners.values,
        ...pending,
      ]);

  @override
  Future<void> clearMarks(
    Set<String>? keys, {
    ClearMarksSnapshot? snapshot,
  }) async {
    final selected = snapshot ?? captureMarks();
    final states = <String, _WordProjection>{};
    final marks = <String, _MarkProjection>{};
    await _db.transaction((txn) async {
      final revealed = await txn.query('word_state', where: 'is_black = 1');
      for (final row in revealed) {
        final key = row['word_key'] as String;
        if (keys != null && !keys.contains(key)) continue;
        final winner = (await txn.rawQuery(
          'SELECT w.action_uuid, $_wordTime AS created_at FROM $_wordActionsTimed '
          'WHERE w.word_key = ? ORDER BY $_wordTime DESC, w.action_uuid DESC LIMIT 1',
          [key],
        )).single;
        if (!selected.ids.contains(winner['action_uuid'])) continue;
        final at = _after(winner['created_at'] as int, selected.at);
        final uuid = const Uuid().v4();
        await txn.insert('word_actions', {
          'action_uuid': uuid,
          'device_id': deviceId,
          'word_key': key,
          'target_black': 0,
        });
        await txn.insert('word_action_times', {
          'action_uuid': uuid,
          'created_at': at,
        });
        states[key] = await _settleWord(txn, key, exists: true);
      }
      final marked = await txn.query('word_marks', where: 'style IS NOT NULL');
      for (final row in marked) {
        final key = row['word_key'] as String;
        if (keys != null && !keys.contains(key)) continue;
        final kind = MarkKind.values.byName(row['kind'] as String);
        final winner = (await txn.query(
          'mark_actions',
          where: 'action_uuid = ?',
          whereArgs: [row['last_action_uuid']],
        )).single;
        if (!selected.ids.contains(winner['action_uuid'])) continue;
        final at = _after(winner['created_at'] as int, selected.at);
        final uuid = const Uuid().v4();
        await txn.insert('mark_actions', {
          'action_uuid': uuid,
          'device_id': deviceId,
          'created_at': at,
          'word_key': key,
          'kind': kind.name,
          'style': null,
          'color': null,
        });
        await _settleMark(txn, key, kind);
        marks[key] = await _readMarks(txn, key);
      }
    });
    _states.addAll(states);
    for (final entry in marks.entries) {
      _applyMarks(entry.key, entry.value);
    }
    if (states.isNotEmpty || marks.isNotEmpty) _localChanges.add(null);
  }

  static Future<_WordProjection?> _readWord(
    DatabaseExecutor txn,
    String key,
  ) async {
    final rows = await txn.query(
      'word_state',
      where: 'word_key = ?',
      whereArgs: [key],
    );
    return rows.isEmpty ? null : _decode(rows.single);
  }

  static Future<Map<String, Object?>> _wordWinner(
    DatabaseExecutor txn,
    String key,
  ) async => (await txn.rawQuery(
    'SELECT w.action_uuid, w.target_black FROM $_wordActionsTimed '
    'WHERE w.word_key = ? ORDER BY $_wordTime DESC, w.action_uuid DESC LIMIT 1',
    [key],
  )).single;

  static Future<_WordProjection> _settleWord(
    DatabaseExecutor txn,
    String key, {
    required bool exists,
  }) async {
    final winner = await _wordWinner(txn, key);
    final count =
        (await txn.rawQuery(
              'SELECT COUNT(*) AS n FROM reveal_events r JOIN word_actions w '
              'ON w.action_uuid = r.action_uuid WHERE w.word_key = ?',
              [key],
            )).single['n']
            as int;
    final values = <String, Object?>{
      'word_key': key,
      'is_black': winner['target_black'],
      'reveal_count': count,
      'last_action_uuid': winner['action_uuid'],
    };
    if (exists) {
      await txn.update(
        'word_state',
        values,
        where: 'word_key = ?',
        whereArgs: [key],
      );
    } else {
      await txn.insert('word_state', values);
    }
    return _decode(values);
  }

  @override
  String? syncValue(String key) => _sync[key];

  @override
  Future<void> saveSyncValues(Map<String, String?> values) async {
    await _db.transaction((txn) => _writeSyncValues(txn, values));
    _cacheSyncValues(values);
  }

  static Future<void> _writeSyncValues(
    DatabaseExecutor txn,
    Map<String, String?> values,
  ) async {
    for (final MapEntry(:key, :value) in values.entries) {
      if (value == null) {
        await txn.delete(
          'local_metadata',
          where: 'key = ?',
          whereArgs: ['$_syncPrefix$key'],
        );
      } else {
        await txn.insert('local_metadata', {
          'key': '$_syncPrefix$key',
          'value': value,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    }
  }

  void _cacheSyncValues(Map<String, String?> values) {
    for (final MapEntry(:key, :value) in values.entries) {
      if (value == null) {
        _sync.remove(key);
      } else {
        _sync[key] = value;
      }
    }
  }

  static bool _isWird(SyncKind kind) =>
      kind == SyncKind.plan || kind == SyncKind.dayLog;
  static String _wirdProjection(SyncKind kind) =>
      kind == SyncKind.plan ? 'plans' : 'day_logs';

  /// The action and its projection commit together; edits never delete history.
  Future<void> saveWird(
    SyncKind kind,
    String planKind,
    Map<String, Object?> data, {
    String? date,
    int? createdAt,
  }) async {
    final fields = <String, Object?>{
      'kind': planKind,
      'data': data,
      'date': ?date,
    };
    if (!_isWird(kind) || !validWird(kind.collection, fields)) {
      throw ArgumentError('planner action');
    }
    await _db.transaction((txn) async {
      final latest = await _latest(
        txn,
        'SELECT MAX(created_at) AS latest FROM ${kind.collection} '
        'WHERE device_id = ? OR (kind = ?${kind == SyncKind.dayLog ? ' AND date = ?' : ''})',
        [deviceId, planKind, if (kind == SyncKind.dayLog) date],
      );
      await txn.insert(kind.collection, {
        'action_uuid': const Uuid().v4(),
        'device_id': deviceId,
        'created_at': _after(
          latest,
          createdAt ?? DateTime.now().toUtc().millisecondsSinceEpoch,
        ),
        'kind': planKind,
        if (kind == SyncKind.dayLog) 'date': date,
        'data': jsonEncode(data),
      });
      await _settleWird(txn, kind, planKind, date);
    });
    _localChanges.add(null);
  }

  Future<List<Map<String, Object?>>> wirdValues(SyncKind kind) async {
    if (!_isWird(kind)) throw ArgumentError('planner kind');
    return [
      for (final row in await _db.query(
        _wirdProjection(kind),
        orderBy: kind == SyncKind.plan ? 'kind' : 'date, kind',
      ))
        {
          'kind': row['kind'],
          if (kind == SyncKind.dayLog) 'date': row['date'],
          'data': jsonDecode(row['data'] as String),
        },
    ];
  }

  static Future<void> _settleWird(
    DatabaseExecutor txn,
    SyncKind kind,
    String planKind,
    String? date,
  ) async {
    final daily = kind == SyncKind.dayLog;
    final winner = (await txn.query(
      kind.collection,
      where: daily ? 'kind = ? AND date = ?' : 'kind = ?',
      whereArgs: [planKind, if (daily) date],
      orderBy: 'created_at DESC, action_uuid DESC',
      limit: 1,
    )).single;
    await txn.insert(_wirdProjection(kind), {
      'kind': planKind,
      if (daily) 'date': date,
      'data': winner['data'],
      'last_action_uuid': winner['action_uuid'],
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<List<SyncRecord>> pendingUploads(
    SyncKind kind, {
    int limit = 200,
  }) async {
    switch (kind) {
      case SyncKind.plan:
      case SyncKind.dayLog:
        return [
          for (final row in await _db.rawQuery(
            'SELECT * FROM ${kind.collection} a WHERE ${_notUploaded('a')} ORDER BY a.local_seq LIMIT ?',
            [limit],
          ))
            _record(kind, row, {
              'kind': row['kind'],
              if (kind == SyncKind.dayLog) 'date': row['date'],
              'data': jsonDecode(row['data'] as String),
            }),
        ];
      case SyncKind.word:
        final rows = await _db.rawQuery(
          'SELECT w.action_uuid, w.device_id, $_wordTime AS created_at, w.word_key, '
          'w.target_black, r.action_uuid IS NOT NULL AS counted '
          'FROM $_wordActionsTimed LEFT JOIN reveal_events r ON r.action_uuid = w.action_uuid '
          'WHERE ${_notUploaded('w')} ORDER BY w.local_seq LIMIT ?',
          [limit],
        );
        return [
          for (final row in rows)
            _record(kind, row, {
              'word': row['word_key'],
              'black': row['target_black'] == 1,
              'counted': row['counted'] == 1,
            }),
        ];
      case SyncKind.mark:
        final rows = await _db.rawQuery(
          'SELECT * FROM mark_actions a WHERE ${_notUploaded('a')} ORDER BY a.local_seq LIMIT ?',
          [limit],
        );
        return [
          for (final row in rows)
            _record(kind, row, {
              'word': row['word_key'],
              'kind': row['kind'],
              'style': row['style'] ?? '',
              'color': row['color'] ?? '',
            }),
        ];
      case SyncKind.bookmark:
        final rows = await _db.rawQuery(
          'SELECT * FROM bookmark_actions a WHERE ${_notUploaded('a')} ORDER BY a.local_seq LIMIT ?',
          [limit],
        );
        return [
          for (final row in rows)
            _record(kind, row, {
              'page': row['page'],
              'saved': row['saved'] == 1,
            }),
        ];
    }
  }

  static SyncRecord _record(
    SyncKind kind,
    Map<String, Object?> row,
    Map<String, Object?> fields,
  ) => SyncRecord(
    kind,
    row['action_uuid'] as String,
    row['device_id'] as String,
    row['created_at'] as int,
    fields,
  );

  @override
  Future<int> pendingCount() async {
    var total = 0;
    for (final table in [for (final kind in SyncKind.values) kind.collection]) {
      total +=
          (await _db.rawQuery(
                'SELECT COUNT(*) AS n FROM $table a WHERE ${_notUploaded('a')}',
              )).single['n']
              as int;
    }
    return total;
  }

  // The server may clamp a future time; adopting it keeps every device on the same order.
  @override
  Future<void> markUploaded(
    SyncRecord record, {
    required int serverTime,
  }) async {
    if (_isWird(record.kind)) {
      await _db.transaction((txn) async {
        await txn.insert('uploaded_actions', {
          'action_uuid': record.uuid,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
        await txn.update(
          record.kind.collection,
          {'created_at': serverTime},
          where: 'action_uuid = ?',
          whereArgs: [record.uuid],
        );
        await _settleWird(
          txn,
          record.kind,
          record.fields['kind'] as String,
          record.fields['date'] as String?,
        );
      });
      if (serverTime != record.createdAt) {
        _remoteChanges.add(const SyncChange({}, false, planner: true));
      }
      return;
    }
    final adopt = serverTime != record.createdAt;
    final (states, marks, bookmarks) = await _db.transaction((txn) async {
      await txn.insert('uploaded_actions', {
        'action_uuid': record.uuid,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
      final states = <String, _WordProjection>{};
      final marks = <String, _MarkProjection>{};
      final bookmarks = <int, int?>{};
      if (!adopt) return (states, marks, bookmarks);
      final uuid = [record.uuid];
      switch (record.kind) {
        case SyncKind.plan:
        case SyncKind.dayLog:
          throw StateError('handled above');
        case SyncKind.word:
          await txn.insert('word_action_times', {
            'action_uuid': record.uuid,
            'created_at': serverTime,
          }, conflictAlgorithm: ConflictAlgorithm.replace);
          final key = record.fields['word'] as String;
          states[key] = await _settleWord(txn, key, exists: true);
        case SyncKind.mark:
          await txn.update(
            'mark_actions',
            {'created_at': serverTime},
            where: 'action_uuid = ?',
            whereArgs: uuid,
          );
          final key = record.fields['word'] as String;
          await _settleMark(
            txn,
            key,
            MarkKind.values.byName(record.fields['kind'] as String),
          );
          marks[key] = await _readMarks(txn, key);
        case SyncKind.bookmark:
          await txn.update(
            'bookmark_actions',
            {'created_at': serverTime},
            where: 'action_uuid = ?',
            whereArgs: uuid,
          );
          final page = record.fields['page'] as int;
          bookmarks[page] = await _settleBookmark(txn, page);
      }
      return (states, marks, bookmarks);
    });
    _states.addAll(states);
    marks.forEach(_applyMarks);
    _applyBookmarks(bookmarks);
    final change = SyncChange({
      ...states.keys,
      ...marks.keys,
    }, bookmarks.isNotEmpty);
    if (!change.isEmpty) _remoteChanges.add(change);
  }

  @override
  Stream<SyncChange> get remoteChanges => _remoteChanges.stream;

  @override
  Stream<void> get localChanges => _localChanges.stream;

  @override
  Future<SyncChange> applyRemote(
    List<SyncRecord> records, {
    Map<String, String?> metadata = const {},
  }) async {
    var planner = false;
    final (words, marks, pages) = await _db.transaction((txn) async {
      final words = <String, bool>{};
      final marks = <String, Set<MarkKind>>{};
      final pages = <int>{};
      for (final record in records) {
        if (!await _insertRemote(txn, record, words, marks, pages)) continue;
        planner = planner || _isWird(record.kind);
        await txn.insert('uploaded_actions', {
          'action_uuid': record.uuid,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
      final states = <String, _WordProjection>{
        for (final MapEntry(:key, :value) in words.entries)
          key: await _settleWord(txn, key, exists: value),
      };
      final settledMarks = <String, _MarkProjection>{};
      for (final MapEntry(:key, :value) in marks.entries) {
        for (final kind in value) {
          await _settleMark(txn, key, kind);
        }
        settledMarks[key] = await _readMarks(txn, key);
      }
      final bookmarks = <int, int?>{
        for (final page in pages) page: await _settleBookmark(txn, page),
      };
      await _writeSyncValues(txn, metadata);
      return (states, settledMarks, bookmarks);
    });
    _states.addAll(words);
    marks.forEach(_applyMarks);
    _applyBookmarks(pages);
    _cacheSyncValues(metadata);
    final change = SyncChange(
      {...words.keys, ...marks.keys},
      pages.isNotEmpty,
      planner: planner,
    );
    if (!change.isEmpty) _remoteChanges.add(change);
    return change;
  }

  // Returns false for a known or malformed record, which is skipped.
  Future<bool> _insertRemote(
    Transaction txn,
    SyncRecord record,
    Map<String, bool> words,
    Map<String, Set<MarkKind>> marks,
    Set<int> pages,
  ) async {
    final fields = record.fields;
    final base = {'action_uuid': record.uuid, 'device_id': record.device};
    switch (record.kind) {
      case SyncKind.plan:
      case SyncKind.dayLog:
        if (!validWird(record.kind.collection, fields) ||
            await _known(txn, record.kind.collection, record.uuid)) {
          return false;
        }
        await txn.insert(record.kind.collection, {
          ...base,
          'created_at': record.createdAt,
          'kind': fields['kind'],
          if (record.kind == SyncKind.dayLog) 'date': fields['date'],
          'data': jsonEncode(fields['data']),
        });
        await _settleWird(
          txn,
          record.kind,
          fields['kind'] as String,
          fields['date'] as String?,
        );
      case SyncKind.word:
        final key = fields['word'], black = fields['black'];
        final counted = fields['counted'] == true;
        if (key is! String ||
            !_wordKeyPattern.hasMatch(key) ||
            black is! bool) {
          return false;
        }
        if (counted && !black) return false;
        if (await _known(txn, 'word_actions', record.uuid)) return false;
        words[key] ??= await _readWord(txn, key) != null;
        await txn.insert('word_actions', {
          ...base,
          'word_key': key,
          'target_black': black ? 1 : 0,
        });
        await txn.insert('word_action_times', {
          'action_uuid': record.uuid,
          'created_at': record.createdAt,
        });
        if (counted) {
          await txn.insert('reveal_events', {'action_uuid': record.uuid});
        }
      case SyncKind.mark:
        final key = fields['word'];
        final kind = MarkKind.values.asNameMap()[fields['kind']];
        final style = MarkStyle.values.asNameMap()[fields['style']];
        final color = MarkColor.values.asNameMap()[fields['color']];
        final removal = fields['style'] == '' && fields['color'] == '';
        if (key is! String || !_wordKeyPattern.hasMatch(key) || kind == null) {
          return false;
        }
        if (!removal && (style?.kind != kind || color == null)) return false;
        if (await _known(txn, 'mark_actions', record.uuid)) return false;
        await txn.insert('mark_actions', {
          ...base,
          'created_at': record.createdAt,
          'word_key': key,
          'kind': kind.name,
          'style': removal ? null : style!.name,
          'color': removal ? null : color!.name,
        });
        (marks[key] ??= {}).add(kind);
      case SyncKind.bookmark:
        final page = fields['page'], saved = fields['saved'];
        if (page is! int || page < 1 || page > 604 || saved is! bool) {
          return false;
        }
        if (await _known(txn, 'bookmark_actions', record.uuid)) return false;
        await txn.insert('bookmark_actions', {
          ...base,
          'created_at': record.createdAt,
          'page': page,
          'saved': saved ? 1 : 0,
        });
        pages.add(page);
    }
    return true;
  }

  Future<void> close() async {
    await _remoteChanges.close();
    await _localChanges.close();
    await _db.close();
  }
}

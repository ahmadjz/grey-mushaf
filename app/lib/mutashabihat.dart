import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import 'quran_index.dart';

const _maxDatasetBytes = 10000000;

class QuranCells {
  QuranCells.fromJson(Map<String, dynamic> json)
    : cells = {
        for (final entry in json.entries)
          entry.key: Map<String, String>.unmodifiable(
            (entry.value as Map).cast<String, String>(),
          ),
      };
  final Map<String, Map<String, String>> cells;
}

class MutashabihatMember {
  MutashabihatMember(this.ayah, this.ranges, this.diff);
  final String ayah;
  final Set<int> ranges, diff;
}

class MutashabihatExplanation {
  const MutashabihatExplanation(
    this.bookTitle,
    this.ayahs,
    this.quote,
    this.summary,
  );

  final String bookTitle, quote, summary;
  final List<String> ayahs;
}

class MutashabihatData {
  MutashabihatData._(
    this.version,
    this.entries,
    this.byWord,
    this._explanations,
  );
  final int version;
  final Map<String, List<MutashabihatMember>> entries;
  final Map<String, List<String>> byWord;
  final Map<String, List<MutashabihatExplanation>> _explanations;

  static const _bookTitles = {
    'burhan': 'البرهان',
    'durra': 'درة التنزيل',
    'kashf-al-maani': 'كشف المعاني',
    'milak': 'ملاك التأويل',
  };

  // Merging entries can append a citation hash and collision suffixes.
  static final _citationAlias = RegExp(r'(?:-[0-9a-f]{12}(?:-x)*)+$');

  static List<MutashabihatExplanation> _readExplanations(
    List records,
    Map<String, String> bookReferences,
    Map<String, List> memberSources,
  ) {
    final result = <MutashabihatExplanation>[];
    final seen = <(String, String, String, String)>{};
    for (final record in records) {
      if (record case {
        'source_id': final String id,
        'ayahs': final List ayahs,
        'quote': final String quote,
        'summary': final String summary,
      }) {
        final ref = bookReferences[id];
        if (ref == null ||
            quote.trim().isEmpty ||
            summary.trim().isEmpty ||
            ayahs.isEmpty ||
            ayahs.toSet().length != ayahs.length ||
            !ayahs.every(
              (ayah) => memberSources[ayah]?.contains(id) ?? false,
            )) {
          continue;
        }
        final parts = ref.split('،');
        final titlePart = parts.length > 1 ? parts[1].trim() : '';
        final title =
            _bookTitles[id.replaceFirst(_citationAlias, '')] ??
            (titlePart.isEmpty ? ref.trim() : titlePart);
        if (title.isEmpty) continue;
        final covered = List<String>.unmodifiable(ayahs);
        final scope = (covered.toList()..sort()).join(',');
        if (seen.add((id, scope, quote, summary))) {
          result.add(MutashabihatExplanation(title, covered, quote, summary));
        }
      }
    }
    return result;
  }

  static MutashabihatData decode(
    String raw,
    QuranCells texts,
    QuranIndex index,
  ) {
    try {
      final json = jsonDecode(raw) as Map;
      if (json['schema'] != 1 ||
          json['word_system'] != 'qul-v4-hafs' ||
          json['version'] is! int ||
          json['version'] < 1) {
        throw const FormatException('Unsupported dataset');
      }
      final entries = <String, List<MutashabihatMember>>{};
      final byWord = <String, List<String>>{};
      final bySurah = <String, List<String>>{};
      final explanations = <String, List<MutashabihatExplanation>>{};
      Set<int> positions(Object? raw) {
        final result = <int>{};
        var previous = 0;
        for (final range in raw as List) {
          final lo = range[0] as int, hi = range[1] as int;
          if (range.length != 2 || lo <= previous || hi < lo || hi > 1000) {
            throw const FormatException('Bad cell range');
          }
          result.addAll(Iterable.generate(hi - lo + 1, (i) => lo + i));
          previous = hi;
        }
        if (result.isEmpty) throw const FormatException('Empty range');
        return result;
      }

      for (final entry in json['entries'] as List) {
        final id = entry['id'] as String;
        if (id.isEmpty ||
            entries.containsKey(id) ||
            entry['status'] != 'verified' ||
            !const {'pair', 'family', 'continuation'}.contains(entry['kind']) ||
            (entry.containsKey('note') &&
                (entry['note'] is! String ||
                    (entry['note'] as String).isEmpty))) {
          throw const FormatException('Bad entry');
        }
        final sources = <String>{};
        final bookReferences = <String, String>{};
        for (final source in entry['sources'] as List) {
          if (!const {'memorizer', 'book', 'list'}.contains(source['type']) ||
              (source['ref'] as String).isEmpty ||
              (source['locator'] as String).isEmpty) {
            throw const FormatException('Missing source');
          }
          final sourceId = source['id'] as String;
          sources.add(sourceId);
          if (source['type'] == 'book') {
            bookReferences[sourceId] = source['ref'] as String;
          }
        }
        bool sourced(Object? ids) =>
            ids is List && ids.isNotEmpty && ids.every(sources.contains);
        final members = <MutashabihatMember>[];
        for (final member in entry['members'] as List) {
          final ayah = member['ayah'] as String;
          final parts = ayah.split(':').map(int.parse).toList();
          if (parts.length != 2 ||
              index.pageOf(parts[0], parts[1]) == null ||
              !sourced(member['source_ids']) ||
              members.any((m) => m.ayah == ayah)) {
            throw const FormatException('Bad member');
          }
          final ranges = positions(member['ranges']);
          final hasDiff = member.containsKey('diff') as bool;
          if (!hasDiff &&
              (member.containsKey('diff_source_ids') ||
                  member.containsKey('diff_evidence'))) {
            throw const FormatException('Orphan diff evidence');
          }
          final diff = !hasDiff ? <int>{} : positions(member['diff']);
          if (!ranges.containsAll(diff) ||
              (diff.isNotEmpty &&
                  (!sourced(member['diff_source_ids']) ||
                      (member['diff_evidence'] as String).isEmpty))) {
            throw const FormatException('Unsourced diff');
          }
          if (texts.cells[ayah] == null ||
              ranges.any((cell) => !texts.cells[ayah]!.containsKey('$cell'))) {
            throw const FormatException('Missing cell text');
          }
          members.add(MutashabihatMember(ayah, ranges, diff));
          final surahIds = bySurah.putIfAbsent('${parts[0]}', () => []);
          if (!surahIds.contains(id)) surahIds.add(id);
          for (final cell in ranges) {
            byWord.putIfAbsent('$ayah:$cell', () => []).add(id);
          }
        }
        if (members.length < 2) {
          throw const FormatException('Incomplete family');
        }
        entries[id] = members;
        if (entry['explanations'] case final List records
            when records.isNotEmpty) {
          final items = _readExplanations(records, bookReferences, {
            for (final member in entry['members'] as List)
              member['ayah'] as String: member['source_ids'] as List,
          });
          if (items.isNotEmpty) explanations[id] = items;
        }
      }
      bool sameIndex(Object? value, Map<String, List<String>> expected) {
        if (value is! Map || value.length != expected.length) return false;
        return expected.entries.every(
          (e) =>
              value[e.key] is List &&
              listEquals((value[e.key] as List).cast<String>(), e.value),
        );
      }

      if (!sameIndex(json['by_word'], byWord) ||
          !sameIndex(json['by_surah'], bySurah)) {
        throw const FormatException('Invalid lookup index');
      }
      return MutashabihatData._(
        json['version'] as int,
        entries,
        byWord,
        explanations,
      );
    } on FormatException {
      rethrow;
    } on Object {
      throw const FormatException('Malformed dataset');
    }
  }

  Map<String, Set<int>> places(String location) {
    final result = <String, Set<int>>{};
    for (final id in byWord[location] ?? <String>[]) {
      for (final member in entries[id]!) {
        result.putIfAbsent(member.ayah, () => {}).addAll(member.diff);
      }
    }
    return result;
  }

  Iterable<MutashabihatExplanation> explanationsAt(String location) sync* {
    final ids = byWord[location];
    if (ids == null) return;
    final ayah = location.substring(0, location.lastIndexOf(':'));
    for (final id in ids) {
      yield* (_explanations[id] ?? const []).where(
        (item) => item.ayahs.contains(ayah),
      );
    }
  }
}

class CachedMutashabihat {
  CachedMutashabihat(this.manifest, this.bytes);
  final String manifest;
  final Uint8List bytes;
}

abstract class MutashabihatCache {
  Future<CachedMutashabihat?> read();
  Future<bool> claim(DateTime now);
  Future<void> save(CachedMutashabihat value);
  Future<void> close();
}

class SqliteMutashabihatCache implements MutashabihatCache {
  SqliteMutashabihatCache(this.db, {this.sharedWebConnection = false});
  final Database db;
  final bool sharedWebConnection;
  static Future<SqliteMutashabihatCache> open({
    bool web = kIsWeb,
    DatabaseFactory? factory,
  }) async => SqliteMutashabihatCache(
    await (factory ?? databaseFactory).openDatabase(
      web
          ? 'mutashabihat.db'
          : path.join(await getDatabasesPath(), 'mutashabihat.db'),
      options: OpenDatabaseOptions(
        version: 1,
        singleInstance: web,
        onCreate: (db, _) async {
          await db.execute(
            'CREATE TABLE cache (id INTEGER PRIMARY KEY, attempted INTEGER, manifest TEXT, payload BLOB)',
          );
          await db.insert('cache', {'id': 1});
        },
      ),
    ),
    sharedWebConnection: web,
  );
  @override
  Future<CachedMutashabihat?> read() => db.transaction((txn) async {
    final row = (await txn.rawQuery(
      'SELECT manifest, length(payload) AS payload_bytes FROM cache WHERE id = 1',
    )).single;
    final manifest = row['manifest'] as String?;
    if (manifest == null) return null;
    final length = row['payload_bytes'] as int;
    if (length > _maxDatasetBytes) {
      throw const FormatException('Dataset too large');
    }
    final bytes = Uint8List(length);
    // Android cannot return a full-size dataset in one CursorWindow row.
    const chunkSize = 1024 * 1024;
    for (var offset = 0; offset < length; offset += chunkSize) {
      final rows = await txn.rawQuery(
        'SELECT substr(payload, ?, ?) AS chunk FROM cache WHERE id = 1',
        [offset + 1, chunkSize],
      );
      final chunk = rows.single['chunk'] as Uint8List;
      bytes.setRange(offset, offset + chunk.length, chunk);
    }
    return CachedMutashabihat(manifest, bytes);
  });

  @override
  Future<bool> claim(DateTime now) async =>
      await db.update(
        'cache',
        {'attempted': now.millisecondsSinceEpoch},
        where: 'id = 1 AND (attempted IS NULL OR attempted <= ?)',
        whereArgs: [
          now.subtract(const Duration(days: 1)).millisecondsSinceEpoch,
        ],
      ) ==
      1;
  @override
  Future<void> save(CachedMutashabihat value) async {
    await db.transaction(
      (txn) => txn.update('cache', {
        'manifest': value.manifest,
        'payload': value.bytes,
      }, where: 'id = 1'),
    );
  }

  @override
  Future<void> close() async {
    if (!sharedWebConnection) {
      await db.close();
    }
  }
}

class MutashabihatRepository {
  MutashabihatRepository._(
    this.data,
    this.texts,
    this.index,
    this._cache,
    this._client,
    this._now,
  );
  MutashabihatData data;
  final QuranCells texts;
  final QuranIndex index;
  final MutashabihatCache? _cache;
  final http.Client _client;
  final DateTime Function() _now;
  DateTime? _attempted;
  Future<void>? _checking;
  bool _closed = false;
  static final _base = Uri.parse(
    'https://mushaf.ahmadjz.tech/datasets/mutashabihat/',
  );

  static Map<String, dynamic> _manifest(String raw) {
    final m = jsonDecode(raw) as Map<String, dynamic>;
    final v = m['version'];
    if (m['schema'] != 1 ||
        v is! int ||
        v < 1 ||
        v > 2147483647 ||
        m['url'] != 'releases/$v/mutashabihat.json' ||
        m['bytes'] is! int ||
        m['bytes'] < 1 ||
        m['bytes'] > _maxDatasetBytes ||
        m['sha256'] is! String ||
        !RegExp(r'^[a-f0-9]{64}$').hasMatch(m['sha256'] as String)) {
      throw const FormatException('Invalid manifest');
    }
    return m;
  }

  static MutashabihatData _verify(
    CachedMutashabihat value,
    QuranCells texts,
    QuranIndex index,
  ) {
    final m = _manifest(value.manifest);
    if (value.bytes.length != m['bytes'] ||
        sha256.convert(value.bytes).toString() != m['sha256']) {
      throw const FormatException('Dataset digest mismatch');
    }
    final data = MutashabihatData.decode(
      utf8.decode(value.bytes),
      texts,
      index,
    );
    if (data.version != m['version']) {
      throw const FormatException('Version mismatch');
    }
    return data;
  }

  static Future<MutashabihatRepository> open({
    AssetBundle? assets,
    MutashabihatCache? cache,
    http.Client? client,
    DateTime Function()? now,
  }) async {
    assets ??= rootBundle;
    final index = await QuranIndex.load(assets);
    final texts = QuranCells.fromJson(
      jsonDecode(await assets.loadString('assets/index/cells.json'))
          as Map<String, dynamic>,
    );
    final bundled = CachedMutashabihat(
      await assets.loadString('assets/mutashabihat/version.json'),
      (await assets.load('assets/mutashabihat/mutashabihat.json')).buffer
          .asUint8List(),
    );
    final validatedBundle = _verify(bundled, texts, index);
    var data = validatedBundle;
    try {
      cache ??= await SqliteMutashabihatCache.open();
      final cached = await cache.read();
      if (cached != null) {
        final good = _verify(cached, texts, index);
        if (good.version > data.version) data = good;
      }
    } on Object {
      data = validatedBundle;
    }
    return MutashabihatRepository._(
      data,
      texts,
      index,
      cache,
      client ?? http.Client(),
      now ?? DateTime.now,
    );
  }

  Future<void> check() =>
      _checking ??= _check().whenComplete(() => _checking = null);
  Future<void> _check() async {
    try {
      final now = _now();
      if (_attempted != null &&
          now.difference(_attempted!) < const Duration(days: 1)) {
        return;
      }
      _attempted = now;
      if (_cache != null && !await _cache.claim(now)) return;
      Future<Uint8List> get(String relative) async {
        final response = await _client
            .get(_base.resolve(relative))
            .timeout(const Duration(seconds: 15));
        if (response.statusCode != 200) {
          throw const FormatException('Dataset HTTP error');
        }
        return response.bodyBytes;
      }

      final manifest = utf8.decode(await get('version.json'));
      final m = _manifest(manifest);
      if ((m['version'] as int) <= data.version) return;
      final value = CachedMutashabihat(manifest, await get(m['url'] as String));
      final next = _verify(value, texts, index);
      await _cache?.save(value);
      data = next;
    } on Object {
      return;
    }
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    await _checking;
    _client.close();
    await _cache?.close();
  }
}

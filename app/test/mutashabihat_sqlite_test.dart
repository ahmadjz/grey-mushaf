import 'dart:async';
import 'dart:typed_data';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/mutashabihat.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// Match the pinned web backend's persistent-database option restriction,
// while exercising the cache against real SQLite on the host.
class WebOptionsFactory implements DatabaseFactory {
  WebOptionsFactory(this.directory);
  final String directory;
  @override
  Future<Database> openDatabase(String name, {OpenDatabaseOptions? options}) {
    if (options?.singleInstance == false) {
      throw ArgumentError('singleInstance: false is not supported on the web');
    }
    return databaseFactoryFfi.openDatabase(
      '$directory/mutashabihat.db',
      options: options,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() => sqliteLookupProof();

void sqliteLookupProof({bool native = false}) {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late String original;
  void proof(String name, Future<void> Function() body) {
    if (native) {
      testWidgets(name, (t) async {
        await t.runAsync(body);
      });
    } else {
      test(name, body);
    }
  }

  setUp(() async {
    if (!native) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    original = await getDatabasesPath();
    dir = await Directory.systemTemp.createTemp('lookup-sqlite-');
    await databaseFactory.setDatabasesPath(dir.path);
  });
  tearDown(() async {
    await databaseFactory.setDatabasesPath(original);
    await dir.delete(recursive: true);
  });

  if (!native) {
    test(
      'web-compatible shared cache remains usable after an old download closes',
      () async {
        final webFactory = WebOptionsFactory(dir.path);
        Database? shared;
        try {
          final held = Completer<http.Response>();
          final entered = Completer<void>();
          final firstCache = await SqliteMutashabihatCache.open(
            web: true,
            factory: webFactory,
          );
          shared = firstCache.db;
          final first = await MutashabihatRepository.open(
            cache: firstCache,
            client: MockClient((_) {
              entered.complete();
              return held.future;
            }),
          );
          final checking = first.check();
          await entered.future;
          final closing = first.close();
          final next = await SqliteMutashabihatCache.open(
            web: true,
            factory: webFactory,
          );
          expect(next.db, same(shared));
          held.complete(http.Response('', 503));
          await checking;
          await closing;
          expect(shared.isOpen, isTrue);
          final good = CachedMutashabihat('newer', Uint8List.fromList([2]));
          await next.save(good);
          await next.close();
          final reopened = await SqliteMutashabihatCache.open(
            web: true,
            factory: webFactory,
          );
          expect((await reopened.read())!.bytes, good.bytes);
          expect(await reopened.claim(DateTime.now()), isFalse);
          await reopened.close();
        } finally {
          // The application, rather than a reader, owns this connection.
          await shared?.close();
        }
      },
    );
  }

  proof('disposed reader cannot close the next reader SQLite handle', () async {
    final held = Completer<http.Response>();
    final entered = Completer<void>();
    final firstCache = await SqliteMutashabihatCache.open();
    final first = await MutashabihatRepository.open(
      cache: firstCache,
      client: MockClient((_) {
        entered.complete();
        return held.future;
      }),
    );
    final checking = first.check();
    await entered.future;
    final closing = first.close(); // Reader.dispose deliberately cannot await.
    final nextCache = await SqliteMutashabihatCache.open();
    final next = await MutashabihatRepository.open(
      cache: nextCache,
      client: MockClient((_) async => http.Response('', 503)),
    );
    try {
      held.complete(http.Response('', 503));
      await checking;
      await closing;
      expect(firstCache.db.isOpen, isFalse);
      expect(nextCache.db.isOpen, isTrue);
      expect(await nextCache.read(), isNull);
      expect(
        await nextCache.claim(DateTime.now().add(const Duration(days: 2))),
        isTrue,
      );
    } finally {
      await next.close();
    }
  });
  proof(
    'SQLite replacement rolls back a fault after the row is written',
    () async {
      var cache = await SqliteMutashabihatCache.open();
      final good = CachedMutashabihat('good', Uint8List.fromList([1, 2]));
      await cache.save(good);
      await cache.db.execute("""
      CREATE TRIGGER interrupt_replacement AFTER UPDATE OF payload ON cache
      BEGIN SELECT RAISE(FAIL, 'injected interruption after write'); END
    """);
      await expectLater(
        cache.save(CachedMutashabihat('new', Uint8List.fromList([3, 4]))),
        throwsA(isA<DatabaseException>()),
      );
      await cache.close();
      cache = await SqliteMutashabihatCache.open();
      try {
        final persisted = (await cache.read())!;
        expect(persisted.manifest, good.manifest);
        expect(persisted.bytes, good.bytes);
      } finally {
        await cache.close();
      }
    },
  );

  proof('concurrent SQLite repositories claim one daily attempt', () async {
    final a = await SqliteMutashabihatCache.open();
    final b = await SqliteMutashabihatCache.open();
    try {
      final now = DateTime.utc(2026, 12, 10);
      final claims = await Future.wait([a.claim(now), b.claim(now)]);
      expect(claims.where((claimed) => claimed), hasLength(1));
      await a.close();
      final reopened = await SqliteMutashabihatCache.open();
      try {
        expect(await reopened.claim(now), isFalse);
      } finally {
        await reopened.close();
      }
      expect(await b.claim(now.add(const Duration(days: 1))), isTrue);
    } finally {
      await a.close();
      await b.close();
    }
  });
}

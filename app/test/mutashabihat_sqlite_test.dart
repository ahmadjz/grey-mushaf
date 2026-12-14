import 'dart:async';
import 'dart:typed_data';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/mutashabihat.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class WebSingleInstanceFactory implements DatabaseFactory {
  WebSingleInstanceFactory(this.directory);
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
        final webFactory = WebSingleInstanceFactory(dir.path);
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
          await reopened.close();
        } finally {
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
    final closing = first.close();
    final nextCache = await SqliteMutashabihatCache.open();
    final requests = <String>[];
    final next = await MutashabihatRepository.open(
      cache: nextCache,
      client: MockClient((request) async {
        requests.add(request.url.path);
        return http.Response('', 503);
      }),
    );
    try {
      held.complete(http.Response('', 503));
      await checking;
      await closing;
      expect(firstCache.db.isOpen, isFalse);
      expect(nextCache.db.isOpen, isTrue);
      expect(await nextCache.read(), isNull);
      await next.check();
      expect(requests, ['/datasets/mutashabihat/version.json']);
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

  proof(
    'startup checks with a recent attempt in the existing SQLite schema',
    () async {
      final old = await SqliteMutashabihatCache.open();
      final attempted = DateTime.now().millisecondsSinceEpoch;
      await old.db.update('cache', {'attempted': attempted}, where: 'id = 1');
      await old.close();
      final cache = await SqliteMutashabihatCache.open();
      final requests = <String>[];
      final repo = await MutashabihatRepository.open(
        cache: cache,
        client: MockClient((request) async {
          requests.add(request.url.path);
          return http.Response('', 503);
        }),
      );
      try {
        await repo.check();
        expect(requests, ['/datasets/mutashabihat/version.json']);
        expect((await cache.db.query('cache')).single['attempted'], attempted);
      } finally {
        await repo.close();
      }
    },
  );
}

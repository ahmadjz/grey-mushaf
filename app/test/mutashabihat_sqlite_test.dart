import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/mutashabihat.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  setUp(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    dir = await Directory.systemTemp.createTemp('lookup-sqlite-');
    await databaseFactory.setDatabasesPath(dir.path);
  });
  tearDown(() async => dir.delete(recursive: true));

  test('disposed reader cannot close the next reader SQLite handle', () async {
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
      expect(nextCache.db.isOpen, isTrue);
      expect(await nextCache.read(), isNull);
      expect(await nextCache.claim(DateTime.now().add(const Duration(days: 2))), isTrue);
    } finally {
      await next.close();
    }
  });
}

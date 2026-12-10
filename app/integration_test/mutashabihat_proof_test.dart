import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/mutashabihat.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../test/mutashabihat_gesture_test.dart';
import '../test/mutashabihat_sqlite_test.dart' show sqliteLookupProof;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('download survives a real SQLite close and reopen', (t) async {
    await t.runAsync(() async {
      final original = await getDatabasesPath();
      final dir = await Directory.systemTemp.createTemp('mutashabihat-proof-');
      MutashabihatRepository? repo;
      try {
        await databaseFactory.setDatabasesPath(dir.path);
        final payload = jsonDecode(
          await rootBundle.loadString('assets/mutashabihat/mutashabihat.json'),
        ) as Map;
        payload['version'] = 2;
        final bytes = utf8.encode(jsonEncode(payload));
        final manifest = jsonEncode({
          'schema': 1,
          'version': 2,
          'url': 'releases/2/mutashabihat.json',
          'bytes': bytes.length,
          'sha256': sha256.convert(bytes).toString(),
        });
        var requests = 0;
        MockClient client() => MockClient((request) async {
          requests++;
          return request.url.path.endsWith('version.json')
              ? http.Response(manifest, 200)
              : http.Response.bytes(bytes, 200);
        });
        repo = await MutashabihatRepository.open(client: client());
        await repo.check();
        expect(repo.data.version, 2);
        await repo.close();
        repo = await MutashabihatRepository.open(client: client());
        expect(repo.data.version, 2);
        await repo.check();
        expect(requests, 2);
        binding.reportData = {
          'phase': 'cache restart',
          'pid': pid,
          'assertions': [
            'verified upgrade persisted in SQLite',
            'reopen loads version 2',
            'persisted throttle prevents another request',
          ],
          'cleanup': 'temporary mutashabihat-proof directory and database removed; no accounts or remote records',
        };
      } finally {
        await repo?.close();
        await deleteDatabase(path.join(dir.path, 'mutashabihat.db'));
        await databaseFactory.setDatabasesPath(original);
        await dir.delete(recursive: true);
      }
    });
  });
  sqliteLookupProof(native: true);
  lookupGestureProof(live: true);
}

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart' as app;
import 'package:greymushaf/mutashabihat.dart';
import 'package:greymushaf/reveal_store.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const phase = String.fromEnvironment(
    'MUTASHABIHAT_PHASE',
    defaultValue: 'read',
  );
  testWidgets('production startup preserves newer cache ($phase)', (t) async {
    final original = await getDatabasesPath();
    final dir = Directory(path.join(original, 'mutashabihat-startup-proof'));
    if (phase == 'write' && await dir.exists()) {
      await dir.delete(recursive: true);
    }
    await dir.create(recursive: true);
    await databaseFactory.setDatabasesPath(dir.path);
    app.Reader? reader;
    try {
      if (phase == 'write') {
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
        final seed = await MutashabihatRepository.open(
          client: MockClient(
            (r) async => r.url.path.endsWith('version.json')
                ? http.Response(manifest, 200)
                : http.Response.bytes(bytes, 200),
          ),
        );
        await seed.check();
        expect(seed.data.version, 2);
        await seed.close();
      }
      // Exercise the real startup path: bundle, default SQLite cache and Reader.
      await app.main();
      await t.pump();
      reader = t.widget<app.Reader>(find.byType(app.Reader));
      expect(reader.mutashabihat!.data.version, 2);
      await reader.mutashabihat!.check();
      expect(reader.mutashabihat!.data.version, 2);
      binding.reportData = {
        'phase': phase,
        'pid': pid,
        'assertions': [
          'production main opens Reader',
          'cached version 2 wins over bundle 1',
          'startup check retains newer cache',
        ],
        'cleanup': phase == 'read'
            ? 'isolated directory removed'
            : 'retained for read process',
        'identifiers': [
          'mutashabihat-startup-proof/mutashabihat.db',
          'mutashabihat-startup-proof/reveals.db',
        ],
      };
    } finally {
      reader?.sync?.dispose();
      await t.pumpWidget(const SizedBox());
      await reader?.mutashabihat?.close();
      await (reader?.store as SqliteRevealStore?)?.close();
      await databaseFactory.setDatabasesPath(original);
      if (phase == 'read') await dir.delete(recursive: true);
    }
  });
}

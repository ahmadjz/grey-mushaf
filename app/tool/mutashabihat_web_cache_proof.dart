import 'dart:convert';
import 'dart:js_interop';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:greymushaf/mutashabihat.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

@JS('globalThis.mutashabihatProof')
external set proofResult(JSString value);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  databaseFactory = databaseFactoryFfiWeb;
  final phase = Uri.base.queryParameters['phase'] ?? 'write';
  MutashabihatRepository? repo;
  try {
    const base = '/datasets/mutashabihat';
    const versionPath = '$base/version.json';
    const releasePath = 'releases/2/mutashabihat.json';
    final requests = <String>[];
    final payload = jsonDecode(
      await rootBundle.loadString('assets/mutashabihat/mutashabihat.json'),
    ) as Map;
    payload['version'] = 2;
    final bytes = utf8.encode(jsonEncode(payload));
    final manifest = jsonEncode({
      'schema': 1,
      'version': 2,
      'url': releasePath,
      'bytes': bytes.length,
      'sha256': sha256.convert(bytes).toString(),
    });
    repo = await MutashabihatRepository.open(
      client: MockClient((r) async {
        requests.add(r.url.path);
        return r.url.path == versionPath
            ? http.Response(manifest, 200)
            : http.Response.bytes(bytes, 200);
      }),
    );
    void check(bool valid, String message) {
      if (!valid) throw StateError(message);
    }

    if (phase == 'read') {
      check(repo.data.version == 2, 'reload lost newer cache');
    }
    await repo.check();
    check(repo.data.version == 2, 'verified release 2 unavailable');
    check(
      listEquals(requests, [
        versionPath,
        if (phase == 'write') '$base/$releasePath',
      ]),
      'unexpected request paths: $requests',
    );
    await repo.close();
    final cache = await SqliteMutashabihatCache.open();
    final persisted = await cache.read();
    check(
      persisted != null && jsonDecode(persisted.manifest)['version'] == 2,
      'release 2 not persisted',
    );
    await cache.close();
    check(cache.db.isOpen, 'reader closed the shared web handle');
    if (phase == 'read') {
      await cache.db.close();
      await deleteDatabase('mutashabihat.db');
      check(!await databaseExists('mutashabihat.db'), 'proof database remains');
    }
    proofResult = jsonEncode({
      'phase': phase,
      'ok': true,
      'version': 2,
      'requests': requests.length,
      'assertions': [
        'verified newer cache',
        phase == 'read'
            ? 'reload fetches only the manifest'
            : 'newer release downloaded',
        'shared handle survives reader close',
      ],
      'identifier': 'mutashabihat.db/cache/1',
      'cleanup': phase == 'read' ? 'database deleted' : 'retained for reload',
    }).toJS;
  } catch (error) {
    proofResult = jsonEncode({'phase': phase, 'ok': false, 'error': '$error'})
        .toJS;
  } finally {
    await repo?.close();
  }
}

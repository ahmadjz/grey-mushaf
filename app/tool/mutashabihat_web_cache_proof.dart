// Build this local proof target, then reload ?phase=write as ?phase=read in
// an isolated browser context. Production still starts at lib/main.dart.
import 'dart:convert';
import 'dart:js_interop';

import 'package:crypto/crypto.dart';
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
    var requests = 0;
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
    repo = await MutashabihatRepository.open(
      client: MockClient((r) async {
        requests++;
        if (phase == 'read') {
          throw StateError('reload must use persisted throttle');
        }
        return r.url.path.endsWith('version.json')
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
    check(requests == (phase == 'write' ? 2 : 0), 'unexpected request count');
    await repo.close();
    final cache = await SqliteMutashabihatCache.open();
    final persisted = await cache.read();
    check(
      persisted != null && jsonDecode(persisted.manifest)['version'] == 2,
      'release 2 not persisted',
    );
    check(!await cache.claim(DateTime.now()), 'daily throttle not persisted');
    await cache.close();
    check(cache.db.isOpen, 'reader closed the shared web handle');
    if (phase == 'read') {
      await cache.db.close(); // Application-level cleanup of this proof only.
      await deleteDatabase('mutashabihat.db');
      check(!await databaseExists('mutashabihat.db'), 'proof database remains');
    }
    proofResult = jsonEncode({
      'phase': phase,
      'ok': true,
      'version': 2,
      'requests': requests,
      'assertions': [
        'verified newer cache',
        'persisted daily throttle',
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

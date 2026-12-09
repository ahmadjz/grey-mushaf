// Local browser proof entry point; the production app still uses lib/main.dart.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:greymushaf/account_screen.dart';
import 'package:greymushaf/sync.dart';

import '../test/sync_fakes.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final engine = SyncEngine(
    FakeLocal(),
    PocketBaseApi(syncServer),
    online: const Stream.empty(),
    poll: null,
  );
  runApp(
    MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(fontFamily: 'Tajawal'),
      home: AccountScreen(engine: engine, popOnSignIn: false),
    ),
  );
}

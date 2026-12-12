import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/surah_list_bar_test.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  surahListBarTests(
    capture: (tester, name) async {
      await binding.convertFlutterSurfaceToImage();
      await SystemChrome.setPreferredOrientations([
        name == 'portrait'
            ? DeviceOrientation.portraitUp
            : DeviceOrientation.landscapeLeft,
      ]);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 2)),
      );
      await tester.pumpAndSettle();
      await binding.takeScreenshot('surah-list-$name');
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 2)),
      );
      await tester.pumpAndSettle();
    },
  );
  tearDownAll(() async {
    await SystemChrome.setPreferredOrientations([]);
    binding.reportData = {
      ...?binding.reportData,
      'phase': 'surah-list-bar',
      'pid': pid,
      'assertions': [
        'RTL bar fits narrow portrait and landscape on both tabs without back arrow',
        'book and platform back preserve live spread despite delayed save',
        'book and back preserve flagged session after search cancellation',
        'fresh flagged menu entry selects the next page or wraps per R148',
        'active flagged menu resumes unchanged page and fixed membership',
        'search, quick jump and wird targets close list and obey R149',
        'wird shading survives book and platform back return',
        'search cancellation and live night mode preserve list tab and scroll',
      ],
      'cleanup': 'memory-only fixtures disposed; orientation reset; no accounts or tokens',
    };
  });
}

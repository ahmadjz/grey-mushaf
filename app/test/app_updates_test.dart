import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/app_updates.dart';
import 'package:greymushaf/update_screens.dart';

Map<String, Object?> configJson({
  String update = 'optional',
  String latest = '1.1.0',
}) => {
  'latest_apk_version': latest,
  'min_supported_apk_version': '1.0.0',
  'update': update,
  'download_url': 'https://mushaf.ahmadjz.tech/app',
  'apk_url': null,
  'changelog': [
    {
      'version': latest,
      'date': '2026-12-04',
      'changes': ['تحسين البحث'],
    },
  ],
};

class MemoryOffers implements UpdateOffers {
  String? offered;
  Completer<String?>? hold;
  @override
  Future<String?> offeredUpdateVersion() async {
    final held = hold;
    hold = null;
    return held == null ? offered : held.future;
  }

  @override
  Future<void> saveOfferedUpdateVersion(String version) async =>
      offered = version;
}

class Harness {
  Harness(Map<String, Object?>? json) : _json = json;
  Map<String, Object?>? _json;
  int loads = 0;
  final opened = <Uri>[];
  OpenDownload? launcher;
  final offers = MemoryOffers();
  late final updates = AppUpdates(
    readVersion: () async => '1.0.0',
    loadConfig: (version) async {
      loads++;
      if (_json == null) throw Exception('offline');
      return AppConfig.fromJson(_json);
    },
  );

  void serve(Map<String, Object?>? json) => _json = json;

  Widget app({TextScaler textScaler = TextScaler.noScaling}) {
    final navigator = GlobalKey<NavigatorState>();
    return MaterialApp(
      navigatorKey: navigator,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: textScaler),
        child: UpdateGate(
          updates: updates,
          offers: offers,
          navigatorKey: navigator,
          openDownload: (uri) async {
            opened.add(uri);
            return launcher == null ? true : await launcher!(uri);
          },
          child: child!,
        ),
      ),
      home: const Scaffold(body: Text('المصحف')),
    );
  }
}

void main() {
  testWidgets(
    'release notes display Latin digits without changing server data',
    (t) async {
      final json = configJson();
      final releases = json['changelog'] as List;
      (releases.single as Map)['changes'] = ['تحسين ١٢ صفحة'];
      final config = AppConfig.fromJson(json);
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(body: ReleaseNotes(changelog: config.changelog)),
        ),
      );
      expect(find.text('• تحسين 12 صفحة'), findsOneWidget);
      expect(config.changelog.single.changes, ['تحسين ١٢ صفحة']);
    },
  );

  group('AppConfig', () {
    test('reads a config whose apk link is null or missing', () {
      expect(AppConfig.fromJson(configJson()).update, UpdateKind.optional);
      final missing = configJson()..remove('apk_url');
      final config = AppConfig.fromJson(missing);
      expect(config.latestVersion, '1.1.0');
      expect(config.downloadUrl, Uri.parse('https://mushaf.ahmadjz.tech/app'));
      expect(config.changelog.single.changes, ['تحسين البحث']);
    });

    test('rejects a malformed config instead of guessing', () {
      for (final broken in [
        configJson()..remove('latest_apk_version'),
        configJson(update: 'soon'),
        configJson()..['changelog'] = null,
        configJson()..['download_url'] = 7,
        <String, Object?>{},
      ]) {
        expect(() => AppConfig.fromJson(broken), throwsFormatException);
      }
      expect(() => AppConfig.fromJson('x'), throwsFormatException);
    });
  });

  group('AppUpdates', () {
    test('a failed or slow check leaves no prompt', () async {
      final failing = AppUpdates(
        readVersion: () async => '1.0.0',
        loadConfig: (_) async => throw Exception('offline'),
      );
      await failing.check();
      expect(failing.config, isNull);

      final slow = AppUpdates(
        readVersion: () async => '1.0.0',
        loadConfig: (_) => Completer<AppConfig>().future,
        timeout: const Duration(milliseconds: 10),
      );
      await slow.check();
      expect(slow.config, isNull);
    });

    test('a failed check keeps a required update in force', () async {
      var online = true;
      final updates = AppUpdates(
        readVersion: () async => '1.0.0',
        loadConfig: (_) async => online
            ? AppConfig.fromJson(configJson(update: 'required'))
            : throw Exception('offline'),
      );
      await updates.check();
      online = false;
      await updates.check();
      expect(updates.config!.update, UpdateKind.required);
    });

    test(
      'an unreadable app version keeps a required update in force',
      () async {
        String? version = '1.0.0';
        final updates = AppUpdates(
          readVersion: () async => version,
          loadConfig: (_) async =>
              AppConfig.fromJson(configJson(update: 'required')),
        );
        await updates.check();
        version = null;
        await updates.check();
        expect(updates.isRequired, isTrue);
      },
    );

    test('firstCheck settles once the first answer or failure is in', () async {
      final answer = Completer<AppConfig>();
      final updates = AppUpdates(
        readVersion: () async => '1.0.0',
        loadConfig: (_) => answer.future,
      );
      var settled = false;
      unawaited(updates.firstCheck.then((_) => settled = true));
      unawaited(updates.check());
      await Future<void>.delayed(Duration.zero);
      expect(settled, isFalse);
      answer.complete(AppConfig.fromJson(configJson(update: 'required')));
      await updates.firstCheck;
      expect(updates.isRequired, isTrue);
    });

    test('no version means no request', () async {
      var loads = 0;
      final updates = AppUpdates(
        readVersion: () async => null,
        loadConfig: (_) async {
          loads++;
          return AppConfig.fromJson(configJson());
        },
      );
      await updates.check();
      expect((updates.config, loads), (null, 0));
    });

    test('a late answer never overwrites a newer one', () async {
      final first = Completer<AppConfig>();
      var call = 0;
      final updates = AppUpdates(
        readVersion: () async => '1.0.0',
        loadConfig: (_) {
          call++;
          return call == 1
              ? first.future
              : Future.value(AppConfig.fromJson(configJson(update: 'none')));
        },
      );
      final older = updates.check();
      await updates.check();
      first.complete(AppConfig.fromJson(configJson(update: 'required')));
      await older;
      expect(updates.config!.update, UpdateKind.none);
    });
  });

  group('Telegram update downloads', () {
    const targets = {
      'website': ('تحميل التحديث', 'https://mushaf.ahmadjz.tech/app'),
      'telegram': ('تحميل من تيليجرام', 'https://t.me/thabit_mushaf'),
    };

    for (final entry in targets.entries) {
      final (label, url) = entry.value;
      testWidgets('optional ${entry.key} waits for success before closing', (
        t,
      ) async {
        final answer = Completer<bool>();
        final harness = Harness(configJson())..launcher = (_) => answer.future;
        await t.pumpWidget(harness.app());
        await t.pumpAndSettle();
        await t.tap(find.text(label));
        await t.pump();
        expect(harness.opened, [Uri.parse(url)]);
        expect(find.byType(AlertDialog), findsOneWidget);
        for (final target in targets.values) {
          expect(
            t
                .widget<ButtonStyleButton>(
                  find.ancestor(
                    of: find.text(target.$1),
                    matching: find.byWidgetPredicate(
                      (widget) => widget is ButtonStyleButton,
                    ),
                  ),
                )
                .onPressed,
            isNull,
          );
        }
        answer.complete(true);
        await t.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);
      });

      for (final throws in [false, true]) {
        final result = throws ? 'throw' : 'false';
        testWidgets(
          'optional ${entry.key} $result keeps inline feedback and allows either retry',
          (t) async {
            final harness = Harness(configJson())
              ..launcher = (_) async {
                if (throws) throw StateError('launch failed');
                return false;
              };
            await t.pumpWidget(harness.app());
            await t.pumpAndSettle();
            await t.tap(find.text(label));
            await t.pumpAndSettle();
            expect(harness.opened, [Uri.parse(url)]);
            expect(
              find.descendant(
                of: find.byType(AlertDialog),
                matching: find.text('تعذر فتح الرابط'),
              ),
              findsOneWidget,
            );
            expect(find.byType(SnackBar), findsNothing);
            for (final target in targets.values) {
              expect(
                t
                    .widget<ButtonStyleButton>(
                      find.ancestor(
                        of: find.text(target.$1),
                        matching: find.byWidgetPredicate(
                          (widget) => widget is ButtonStyleButton,
                        ),
                      ),
                    )
                    .onPressed,
                isNotNull,
              );
            }
            final alternate = targets.values.firstWhere(
              (target) => target.$1 != label,
            );
            await t.tap(find.text(alternate.$1));
            await t.pumpAndSettle();
            harness.launcher = (_) async => true;
            await t.tap(find.text(label));
            await t.pumpAndSettle();
            expect(harness.opened, [
              Uri.parse(url),
              Uri.parse(alternate.$2),
              Uri.parse(url),
            ]);
            expect(find.byType(AlertDialog), findsNothing);
          },
        );

        testWidgets(
          'required ${entry.key} $result shows feedback and stays blocking',
          (t) async {
            final harness = Harness(configJson(update: 'required'))
              ..launcher = (_) async {
                if (throws) throw StateError('launch failed');
                return false;
              };
            await t.pumpWidget(harness.app());
            await t.pumpAndSettle();
            await t.tap(find.text(label));
            await t.pump();
            expect(harness.opened, [Uri.parse(url)]);
            expect(find.text('تعذر فتح الرابط'), findsOneWidget);
            await t.binding.handlePopRoute();
            await t.pumpAndSettle();
            expect(find.text('يلزم تحديث التطبيق'), findsOneWidget);
            expect(find.text('المصحف'), findsNothing);
          },
        );
      }

      testWidgets('required ${entry.key} success remains blocking after Back', (
        t,
      ) async {
        final harness = Harness(configJson(update: 'required'));
        await t.pumpWidget(harness.app());
        await t.pumpAndSettle();
        await t.tap(find.text(label));
        await t.pumpAndSettle();
        expect(harness.opened, [Uri.parse(url)]);
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
        expect(find.text('يلزم تحديث التطبيق'), findsOneWidget);
        expect(find.text('المصحف'), findsNothing);
      });
    }

    for (final back in [false, true]) {
      testWidgets(
        'late success during ${back ? 'Back' : 'Later'} dismissal preserves the underlying route',
        (t) async {
          final navigator = GlobalKey<NavigatorState>();
          final answer = Completer<bool>();
          await t.pumpWidget(
            MaterialApp(
              navigatorKey: navigator,
              home: const Scaffold(body: Text('root')),
            ),
          );
          unawaited(
            navigator.currentState!.push<void>(
              MaterialPageRoute(
                builder: (_) => const Scaffold(body: Text('underlying route')),
              ),
            ),
          );
          await t.pumpAndSettle();
          final context = t.element(find.text('underlying route'));
          unawaited(
            showUpdateDialog(
              context,
              AppConfig.fromJson(configJson()),
              (_) => answer.future,
            ),
          );
          await t.pumpAndSettle();
          await t.tap(find.text('تحميل التحديث'));
          await t.pump();
          expect(find.byType(AlertDialog), findsOneWidget);
          final dialogContext = t.element(find.byType(AlertDialog));
          if (back) {
            await t.binding.handlePopRoute();
          } else {
            await t.tap(find.text('لاحقًا'));
          }
          await t.pump(const Duration(milliseconds: 10));
          expect(dialogContext.mounted, isTrue);
          expect(ModalRoute.of(dialogContext)!.isCurrent, isFalse);
          answer.complete(true);
          await t.pump();
          expect(navigator.currentState!.canPop(), isTrue);
          await t.pumpAndSettle();
          expect(find.text('underlying route'), findsOneWidget);
        },
      );
    }

    testWidgets('pending launch gives way to a required update', (t) async {
      final answer = Completer<bool>();
      final harness = Harness(configJson())..launcher = (_) => answer.future;
      await t.pumpWidget(harness.app());
      await t.pumpAndSettle();
      await t.tap(find.text('تحميل التحديث'));
      await t.pump();
      harness.serve(configJson(update: 'required'));
      await harness.updates.check();
      await t.pumpAndSettle();
      answer.complete(true);
      await t.pumpAndSettle();
      expect(find.text('يلزم تحديث التطبيق'), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      expect(t.takeException(), isNull);
    });

    for (final required in [false, true]) {
      testWidgets(
        '${required ? 'required' : 'optional'} actions fit narrow RTL with large text',
        (t) async {
          t.view.physicalSize = const Size(320, 568);
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.resetPhysicalSize);
          addTearDown(t.view.resetDevicePixelRatio);
          final harness = Harness(
            configJson(update: required ? 'required' : 'optional'),
          )..launcher = (_) async => false;
          await t.pumpWidget(harness.app(textScaler: TextScaler.linear(2)));
          await t.pumpAndSettle();
          expect(
            Directionality.of(t.element(find.text('تحميل التحديث'))),
            TextDirection.rtl,
          );
          for (final target in targets.values) {
            final button = find.text(target.$1);
            await t.ensureVisible(button);
            await t.tap(button);
            await t.pump();
            expect(harness.opened.last, Uri.parse(target.$2));
            expect(t.takeException(), isNull);
          }
          expect(find.text('تعذر فتح الرابط'), findsOneWidget);
          if (!required) {
            await t.ensureVisible(find.text('لاحقًا'));
            await t.tap(find.text('لاحقًا'));
            await t.pumpAndSettle();
            expect(find.byType(AlertDialog), findsNothing);
          }
        },
      );
    }
  });

  group('UpdateGate', () {
    testWidgets('offers an optional update once per version, across restarts', (
      tester,
    ) async {
      final harness = Harness(configJson());
      await tester.pumpWidget(harness.app());
      await tester.pumpAndSettle();
      expect(find.text('يوجد تحديث جديد'), findsOneWidget);
      expect(find.text('• تحسين البحث'), findsOneWidget);
      await tester.tap(find.text('لاحقًا'));
      await tester.pumpAndSettle();
      expect(find.text('يوجد تحديث جديد'), findsNothing);
      expect(harness.offers.offered, '1.1.0');

      await harness.updates.check();
      await tester.pumpAndSettle();
      expect(find.text('يوجد تحديث جديد'), findsNothing);

      final restarted = Harness(configJson())..offers.offered = '1.1.0';
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(restarted.app());
      await tester.pumpAndSettle();
      expect(restarted.loads, 1);
      expect(find.text('يوجد تحديث جديد'), findsNothing);

      restarted.serve(configJson(latest: '1.2.0'));
      await restarted.updates.check();
      await tester.pumpAndSettle();
      expect(find.text('يوجد تحديث جديد'), findsOneWidget);
    });

    testWidgets('the download button opens the download page', (tester) async {
      final harness = Harness(configJson());
      await tester.pumpWidget(harness.app());
      await tester.pumpAndSettle();
      await tester.tap(find.text('تحميل التحديث'));
      await tester.pumpAndSettle();
      expect(harness.opened, [Uri.parse('https://mushaf.ahmadjz.tech/app')]);
      expect(find.text('يوجد تحديث جديد'), findsNothing);
    });

    testWidgets('a required update blocks the app until it is installed', (
      tester,
    ) async {
      final harness = Harness(configJson(update: 'required'));
      await tester.pumpWidget(harness.app());
      await tester.pumpAndSettle();
      expect(find.text('يلزم تحديث التطبيق'), findsOneWidget);
      expect(find.text('المصحف'), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('يلزم تحديث التطبيق'), findsOneWidget);
      await tester.tap(find.text('تحميل التحديث'));
      expect(harness.opened, [Uri.parse('https://mushaf.ahmadjz.tech/app')]);
    });

    testWidgets('an open offer gives way when the update becomes required', (
      tester,
    ) async {
      final harness = Harness(configJson());
      await tester.pumpWidget(harness.app());
      await tester.pumpAndSettle();
      expect(find.text('يوجد تحديث جديد'), findsOneWidget);
      harness.serve(configJson(update: 'required'));
      await harness.updates.check();
      await tester.pumpAndSettle();
      expect(find.text('يلزم تحديث التطبيق'), findsOneWidget);
      expect(find.text('يوجد تحديث جديد'), findsNothing);
    });

    testWidgets('a newer version that lands mid-offer is still offered', (
      tester,
    ) async {
      final harness = Harness(configJson());
      final held = Completer<String?>();
      harness.offers.hold = held;
      await tester.pumpWidget(harness.app());
      await tester.pumpAndSettle();
      harness.serve(configJson(latest: '1.2.0'));
      await harness.updates.check();
      await tester.pump();
      held.complete(null);
      await tester.pumpAndSettle();
      expect(find.text('يوجد تحديث جديد'), findsOneWidget);
      expect(harness.offers.offered, '1.2.0');
    });

    testWidgets('a newer version waits until the open offer is closed', (
      tester,
    ) async {
      final harness = Harness(configJson());
      await tester.pumpWidget(harness.app());
      await tester.pumpAndSettle();
      harness.serve(configJson(latest: '1.2.0'));
      await harness.updates.check();
      await tester.pumpAndSettle();
      expect(find.text('يوجد تحديث جديد'), findsOneWidget);
      await tester.tap(find.text('لاحقًا'));
      await tester.pumpAndSettle();
      expect(find.text('يوجد تحديث جديد'), findsOneWidget);
      expect(harness.offers.offered, '1.2.0');
      await tester.tap(find.text('لاحقًا'));
      await tester.pumpAndSettle();
      expect(find.text('يوجد تحديث جديد'), findsNothing);
    });

    testWidgets('no answer from the server leaves the app as it is', (
      tester,
    ) async {
      final harness = Harness(null);
      await tester.pumpWidget(harness.app());
      await tester.pumpAndSettle();
      expect(find.text('المصحف'), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
    });

    testWidgets('coming back to the app checks again', (tester) async {
      final harness = Harness(configJson(update: 'none'));
      await tester.pumpWidget(harness.app());
      await tester.pumpAndSettle();
      expect(harness.loads, 1);
      harness.serve(configJson());
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(harness.loads, 2);
      expect(find.text('يوجد تحديث جديد'), findsOneWidget);
    });
  });
}

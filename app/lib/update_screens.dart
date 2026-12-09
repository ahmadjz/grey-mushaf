import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_updates.dart';
import 'ui_digits.dart';

typedef OpenDownload = Future<bool> Function(Uri page);

Future<bool> openInBrowser(Uri page) =>
    launchUrl(page, mode: LaunchMode.externalApplication);

class UpdateGate extends StatefulWidget {
  const UpdateGate({
    super.key,
    required this.updates,
    required this.offers,
    required this.navigatorKey,
    required this.child,
    this.openDownload = openInBrowser,
  });

  final AppUpdates updates;
  final UpdateOffers offers;
  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;
  final OpenDownload openDownload;

  @override
  State<UpdateGate> createState() => _UpdateGateState();
}

class _UpdateGateState extends State<UpdateGate> {
  late final AppLifecycleListener _lifecycle;
  bool _offering = false;
  bool _dialogOpen = false;

  @override
  void initState() {
    super.initState();
    widget.updates.addListener(_changed);
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(widget.updates.check()),
    );
    unawaited(widget.updates.check());
  }

  @override
  void dispose() {
    widget.updates.removeListener(_changed);
    _lifecycle.dispose();
    super.dispose();
  }

  void _changed() {
    if (!mounted) return;
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_offer()));
  }

  Future<void> _offer() async {
    final config = widget.updates.config;
    if (_offering ||
        _dialogOpen ||
        config == null ||
        config.update != UpdateKind.optional) {
      return;
    }
    _offering = true;
    try {
      if (await widget.offers.offeredUpdateVersion() == config.latestVersion) {
        return;
      }
      final context = widget.navigatorKey.currentContext;
      if (!mounted || context == null || widget.updates.config != config) {
        return;
      }
      try {
        await widget.offers.saveOfferedUpdateVersion(config.latestVersion);
      } catch (error) {
        debugPrint('Could not remember the update offer: $error');
      }
      if (!context.mounted) return;
      _dialogOpen = true;
      unawaited(
        showUpdateDialog(context, config, widget.openDownload).whenComplete(() {
          _dialogOpen = false;
          if (mounted) unawaited(_offer());
        }),
      );
    } finally {
      _offering = false;
      if (mounted && widget.updates.config != config) unawaited(_offer());
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.updates.config;
    if (config == null || config.update != UpdateKind.required) {
      return widget.child;
    }
    _dialogOpen = false;
    return UpdateRequiredScreen(
      config: config,
      openDownload: widget.openDownload,
    );
  }
}

Future<void> _download(
  BuildContext context,
  AppConfig config,
  OpenDownload openDownload,
) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  var opened = false;
  try {
    opened = await openDownload(config.downloadUrl);
  } catch (_) {}
  if (!opened) {
    messenger?.showSnackBar(
      const SnackBar(content: Text('تعذر فتح صفحة التحميل')),
    );
  }
}

class UpdateRequiredScreen extends StatelessWidget {
  const UpdateRequiredScreen({
    super.key,
    required this.config,
    required this.openDownload,
  });

  final AppConfig config;
  final OpenDownload openDownload;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 448),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'يلزم تحديث التطبيق',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'هذا الإصدار لم يعد يعمل. حمّل الإصدار ${config.latestVersion} وثبّته للمتابعة.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: () =>
                        unawaited(_download(context, config, openDownload)),
                    icon: const Icon(Icons.download),
                    label: const Text('تحميل التحديث'),
                  ),
                  if (config.changelog.isNotEmpty) ...[
                    const SizedBox(height: 32),
                    ReleaseNotes(changelog: config.changelog),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> showUpdateDialog(
  BuildContext context,
  AppConfig config,
  OpenDownload openDownload,
) => showDialog<void>(
  context: context,
  builder: (dialogContext) => AlertDialog(
    title: const Text('يوجد تحديث جديد'),
    content: SingleChildScrollView(
      child: ReleaseNotes(changelog: config.changelog),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(dialogContext).pop(),
        child: const Text('لاحقًا'),
      ),
      FilledButton.icon(
        onPressed: () {
          unawaited(_download(context, config, openDownload));
          Navigator.of(dialogContext).pop();
        },
        icon: const Icon(Icons.download),
        label: const Text('تحميل التحديث'),
      ),
    ],
  ),
);

class ReleaseNotes extends StatelessWidget {
  const ReleaseNotes({super.key, required this.changelog});

  final List<Release> changelog;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final release in changelog) ...[
          Text(
            latinDigits(release.version),
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.end,
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          for (final change in release.changes)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '• ${latinDigits(change)}',
                style: theme.textTheme.bodyMedium,
              ),
            ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

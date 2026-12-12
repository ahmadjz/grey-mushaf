import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_updates.dart';
import 'ui_digits.dart';

typedef OpenDownload = Future<bool> Function(Uri page);

final _telegramDownloadUrl = Uri.parse('https://t.me/thabit_mushaf');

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

Future<bool> _download(Uri target, OpenDownload openDownload) async {
  try {
    return await openDownload(target);
  } catch (_) {
    return false;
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

  Future<void> _openDownload(BuildContext context, Uri target) async {
    final opened = await _download(target, openDownload);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('تعذر فتح الرابط')));
    }
  }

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
                        unawaited(_openDownload(context, config.downloadUrl)),
                    icon: const Icon(Icons.download),
                    label: const Text('تحميل التحديث'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () =>
                        unawaited(_openDownload(context, _telegramDownloadUrl)),
                    icon: const Icon(Icons.download),
                    label: const Text('تحميل من تيليجرام'),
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
  builder: (_) =>
      _OptionalUpdateDialog(config: config, openDownload: openDownload),
);

class _OptionalUpdateDialog extends StatefulWidget {
  const _OptionalUpdateDialog({
    required this.config,
    required this.openDownload,
  });

  final AppConfig config;
  final OpenDownload openDownload;

  @override
  State<_OptionalUpdateDialog> createState() => _OptionalUpdateDialogState();
}

class _OptionalUpdateDialogState extends State<_OptionalUpdateDialog> {
  bool _opening = false;
  bool _failed = false;

  Future<void> _openDownload(Uri target) async {
    if (_opening) return;
    final route = ModalRoute.of(context);
    setState(() {
      _opening = true;
      _failed = false;
    });
    final opened = await _download(target, widget.openDownload);
    // A dismissed dialog stays mounted until its reverse animation finishes.
    if (!mounted || route?.isCurrent != true) return;
    if (opened) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _opening = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('يوجد تحديث جديد'),
    scrollable: true,
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_failed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Semantics(
              liveRegion: true,
              child: Text(
                'تعذر فتح الرابط',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ),
        ReleaseNotes(changelog: widget.config.changelog),
      ],
    ),
    actions: [
      SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              onPressed: _opening
                  ? null
                  : () => unawaited(_openDownload(widget.config.downloadUrl)),
              icon: const Icon(Icons.download),
              label: const Text('تحميل التحديث', textAlign: TextAlign.center),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _opening
                  ? null
                  : () => unawaited(_openDownload(_telegramDownloadUrl)),
              icon: const Icon(Icons.download),
              label: const Text(
                'تحميل من تيليجرام',
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('لاحقًا'),
            ),
          ],
        ),
      ),
    ],
  );
}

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

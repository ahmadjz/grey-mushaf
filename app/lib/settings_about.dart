import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

typedef WebsiteLauncher = Future<bool> Function(Uri uri, LaunchMode mode);

Future<bool> _launchWebsite(Uri uri, LaunchMode mode) =>
    launchUrl(uri, mode: mode);

class SettingsAbout extends StatelessWidget {
  const SettingsAbout({super.key, this.launcher = _launchWebsite});

  final WebsiteLauncher launcher;

  Future<void> _openWebsite(BuildContext context) async {
    var opened = false;
    try {
      opened = await launcher(
        Uri.parse('https://ahmadjz.tech'),
        LaunchMode.externalApplication,
      );
    } catch (_) {
      // Keep Settings usable when the device has no browser available.
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open website')));
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const Divider(height: 40),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              'assets/brand/icon.png',
              width: 64,
              height: 64,
              excludeFromSemantics: true,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              children: [
                Text(
                  'مصحف التثبيت',
                  textDirection: TextDirection.rtl,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Text('Thabit Mushaf', textDirection: TextDirection.ltr),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Semantics(
        link: true,
        child: TextButton(
          key: const ValueKey('developer-link'),
          onPressed: () => _openWebsite(context),
          child: const Wrap(
            alignment: WrapAlignment.center,
            textDirection: TextDirection.rtl,
            spacing: 4,
            children: [
              Text(
                'تم التطوير من قبل أحمد جمعة زبادنة ·',
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.center,
              ),
              // A separate LTR text run is Flutter's equivalent of <bdi dir="ltr">.
              Text('ahmadjz.tech', textDirection: TextDirection.ltr),
            ],
          ),
        ),
      ),
    ],
  );
}

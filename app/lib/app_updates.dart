import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

enum UpdateKind { none, optional, required }

typedef Release = ({String version, String date, List<String> changes});

class AppConfig {
  const AppConfig._(
    this.latestVersion,
    this.update,
    this.downloadUrl,
    this.changelog,
  );

  factory AppConfig.fromJson(Object? json) {
    if (json is! Map) throw const FormatException('config is not an object');
    T field<T>(Map map, String key) => switch (map[key]) {
      final T value => value,
      _ => throw FormatException('bad $key'),
    };
    final update = UpdateKind.values.asNameMap()[field<String>(json, 'update')];
    final downloadUrl = Uri.tryParse(field<String>(json, 'download_url'));
    if (update == null || downloadUrl == null || !downloadUrl.hasScheme) {
      throw const FormatException('bad update or download_url');
    }
    return AppConfig._(
      field<String>(json, 'latest_apk_version'),
      update,
      downloadUrl,
      [
        for (final entry in field<List>(json, 'changelog'))
          if (entry is Map)
            (
              version: field<String>(entry, 'version'),
              date: field<String>(entry, 'date'),
              changes: field<List>(entry, 'changes').cast<String>().toList(),
            )
          else
            throw const FormatException('bad changelog entry'),
      ],
    );
  }

  final String latestVersion;
  final UpdateKind update;
  final Uri downloadUrl;
  final List<Release> changelog;
}

abstract class UpdateOffers {
  Future<String?> offeredUpdateVersion();
  Future<void> saveOfferedUpdateVersion(String version);
}

class AppUpdates extends ChangeNotifier {
  AppUpdates({
    required this.readVersion,
    required this.loadConfig,
    this.timeout = const Duration(seconds: 15),
  });

  final Future<String?> Function() readVersion;
  final Future<AppConfig> Function(String version) loadConfig;
  final Duration timeout;
  AppConfig? _config;
  int _generation = 0;
  final _firstCheck = Completer<void>();

  AppConfig? get config => _config;
  bool get isRequired => _config?.update == UpdateKind.required;
  Future<void> get firstCheck => _firstCheck.future;

  Future<void> check() async {
    final generation = ++_generation;
    AppConfig? config;
    var failed = false;
    try {
      final version = await readVersion();
      if (version == null) {
        failed = true;
      } else {
        config = await loadConfig(version).timeout(timeout);
      }
    } catch (_) {
      failed = true;
    }
    if (generation != _generation) return;
    if (!_firstCheck.isCompleted) _firstCheck.complete();
    if (failed) return;
    _config = config;
    notifyListeners();
  }
}

Future<String?> readAppVersion() async {
  try {
    return await const MethodChannel('tech.ahmadjz.greymushaf/reader')
        .invokeMethod<String>('appVersion');
  } on PlatformException {
    return null;
  } on MissingPluginException {
    return null;
  }
}

Future<AppConfig> Function(String) serverConfig(
  String base,
  http.Client client,
) => (version) async {
  final response = await client.get(
    Uri.parse('$base/api/mushaf/config')
        .replace(queryParameters: {'version': version}),
  );
  if (response.statusCode != 200) {
    throw http.ClientException('config ${response.statusCode}');
  }
  return AppConfig.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
};

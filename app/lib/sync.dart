import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'sync_local.dart';
import 'wird_data.dart';

const syncServer = String.fromEnvironment(
  'SYNC_URL',
  defaultValue: 'https://mushaf.ahmadjz.tech',
);

sealed class SyncProblem implements Exception {
  const SyncProblem(this.message);
  final String message;
  @override
  String toString() => message;
}

class Offline extends SyncProblem {
  const Offline() : super('لا يوجد اتصال');
}

class SignedOut extends SyncProblem {
  const SignedOut() : super('انتهت الجلسة، سجّل الدخول مجددًا');
}

class NotVerified extends SyncProblem {
  const NotVerified() : super('لم يتم تفعيل هذا الحساب بعد');
}

class OtherAccount extends SyncProblem {
  const OtherAccount()
    : super("يحتوي هذا الجهاز على كلمات حساب آخر. سجّل الدخول بذلك الحساب.");
}

class _Stale implements Exception {
  const _Stale();
}

class Refused extends SyncProblem {
  const Refused(super.message);
}

typedef Session = ({String token, String user, String email});

class PocketBaseApi {
  PocketBaseApi(
    this.base, {
    http.Client? client,
    this.retryDelay = const Duration(seconds: 1),
  }) : _client = client ?? http.Client();
  final String base;
  final Duration retryDelay;
  final http.Client _client;
  static const _timeout = Duration(seconds: 20);

  Future<(int, Object?)> _send(
    String method,
    String path, {
    Object? body,
    String? token,
    Duration? timeout = _timeout,
  }) async {
    final request = http.Request(method, Uri.parse('$base$path'))
      ..headers['Content-Type'] = 'application/json';
    if (token != null) request.headers['Authorization'] = token;
    if (body != null) request.body = jsonEncode(body);
    try {
      for (var attempt = 1; ; attempt++) {
        final sent = _client.send(_copy(request));
        final streamed = await (timeout == null ? sent : sent.timeout(timeout));
        final read = http.Response.fromStream(streamed);
        final response = await (timeout == null ? read : read.timeout(timeout));
        if (response.statusCode == 429 && attempt < 6) {
          await Future<void>.delayed(retryDelay * attempt);
          continue;
        }
        final text = response.body;
        return (response.statusCode, text.isEmpty ? null : jsonDecode(text));
      }
    } on SocketException {
      throw const Offline();
    } on http.ClientException {
      throw const Offline();
    } on TimeoutException {
      throw const Offline();
    } on FormatException {
      throw const Refused('أرسل الخادم استجابة غير متوقعة');
    }
  }

  static http.Request _copy(http.Request request) =>
      http.Request(request.method, request.url)
        ..headers.addAll(request.headers)
        ..body = request.body;

  static String? _message(Object? body) =>
      body is Map &&
          body['message'] is String &&
          !RegExp(r'[A-Za-z]').hasMatch(body['message'] as String)
      ? body['message'] as String
      : null;

  static Session _session(Object? body) {
    final map = body as Map;
    final record = map['record'] as Map;
    return (
      token: map['token'] as String,
      user: record['id'] as String,
      email: (record['email'] as String?) ?? '',
    );
  }

  Future<Session> signIn(String email, String password) async {
    final (status, body) = await _send(
      'POST',
      '/api/collections/users/auth-with-password',
      body: {'identity': email, 'password': password},
    );
    if (status == 200) return _session(body);
    if (status == 403) throw const NotVerified();
    if (status == 400) {
      throw const Refused('البريد الإلكتروني أو كلمة المرور غير صحيحة');
    }
    throw Refused(_message(body) ?? 'تعذر تسجيل الدخول ($status)');
  }

  Future<bool> canInvite(String token) async {
    final (status, body) = await _send(
      'GET',
      '/api/mushaf/account-capabilities',
      token: token,
    );
    if (status == 200 && body is Map) return body['canInvite'] == true;
    if (status == 401 || status == 403) throw const SignedOut();
    throw Refused(_message(body) ?? 'تعذر تحميل بيانات الحساب');
  }

  Future<String> createInvite(String token) async {
    final (status, body) = await _send(
      'POST',
      '/api/mushaf/invites',
      token: token,
      body: {},
    );
    if (status == 201 && body is Map && body['code'] is String) {
      return body['code'] as String;
    }
    throw Refused(_message(body) ?? 'تعذر إنشاء الدعوة');
  }

  Future<bool> register(
    String code,
    String name,
    String email,
    String password,
  ) async {
    final (status, body) = await _send(
      'POST',
      '/api/mushaf/signup',
      body: {
        'code': code,
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
      },
    );
    if (status == 201 && body is Map) return body['verificationSent'] == true;
    throw Refused(_message(body) ?? 'تعذر إنشاء الحساب');
  }

  Future<void> requestVerification(String email) =>
      _requestEmail('request-verification', email);
  Future<void> requestPasswordReset(String email) =>
      _requestEmail('request-password-reset', email);

  Future<void> _requestEmail(String action, String email) async {
    final (status, body) = await _send(
      'POST',
      '/api/collections/users/$action',
      body: {'email': email.trim()},
    );
    if (status == 204) return;
    throw Refused(_message(body) ?? 'تعذر إرسال الرسالة، حاول لاحقًا');
  }

  Future<void> openWebSession(String token) async {
    final (status, body) = await _send(
      'POST',
      '/api/mushaf/session',
      token: token,
      timeout: null,
    );
    if (status == 204) return;
    if (status == 401 || status == 403) throw const SignedOut();
    throw Refused(_message(body) ?? 'خطأ في الخادم ($status)');
  }

  Future<void> closeWebSession() async {
    final (status, body) = await _send(
      'DELETE',
      '/api/mushaf/session',
      timeout: null,
    );
    if (status != 204) {
      throw Refused(_message(body) ?? 'خطأ في الخادم ($status)');
    }
  }

  Future<Session> refresh(String token) async {
    final (status, body) = await _send(
      'POST',
      '/api/collections/users/auth-refresh',
      token: token,
    );
    if (status == 200) return _session(body);
    if (status == 401 || status == 403 || status == 404) {
      throw const SignedOut();
    }
    throw Refused(_message(body) ?? 'خطأ في الخادم ($status)');
  }

  Future<int> create(
    String token,
    String collection,
    Map<String, Object?> body,
  ) async {
    for (var attempt = 1; ; attempt++) {
      final (status, response) = await _send(
        'POST',
        '/api/collections/$collection/records',
        body: body,
        token: token,
      );
      if (status == 200) return _serverTime(response, body);
      if (status == 401) throw const SignedOut();
      if (status == 400) {
        final existing = await _find(token, collection, body['uuid'] as String);
        if (existing != null && _samePayload(existing, body)) {
          return _serverTime(existing, body);
        }
        if (existing == null && attempt < 2) continue;
      }
      throw Refused(_message(response) ?? 'رفض الخادم تغييرًا ($status)');
    }
  }

  static int _serverTime(Object? record, Map<String, Object?> body) {
    final time = record is Map ? record['created_at'] : null;
    return time is num ? time.toInt() : body['created_at'] as int;
  }

  static bool _samePayload(Map existing, Map<String, Object?> body) {
    for (final MapEntry(:key, :value) in body.entries) {
      if (key == 'created_at') continue;
      if (!_sameValue(existing[key] ?? '', value ?? '')) return false;
    }
    return true;
  }

  static bool _sameValue(Object? a, Object? b) {
    if (a is Map && b is Map) {
      return a.length == b.length &&
          a.keys.every(
            (key) => b.containsKey(key) && _sameValue(a[key], b[key]),
          );
    }
    if (a is List && b is List) {
      if (a.length != b.length) return false;
      for (var i = 0; i < a.length; i++) {
        if (!_sameValue(a[i], b[i])) return false;
      }
      return true;
    }
    return a == b;
  }

  Future<Map?> _find(String token, String collection, String uuid) async {
    final filter = Uri.encodeQueryComponent('uuid="$uuid"');
    final (status, body) = await _send(
      'GET',
      '/api/collections/$collection/records?filter=$filter&perPage=1&skipTotal=1',
      token: token,
    );
    if (status != 200) return null;
    return ((body as Map)['items'] as List).cast<Map>().firstOrNull;
  }

  Future<List<Map>> listAfter(
    String token,
    String collection,
    int seq,
    int perPage,
  ) async {
    final filter = Uri.encodeQueryComponent('seq>$seq');
    final (status, body) = await _send(
      'GET',
      '/api/collections/$collection/records?filter=$filter&sort=seq&perPage=$perPage&skipTotal=1',
      token: token,
    );
    if (status == 401 || status == 403) throw const SignedOut();
    if (status != 200) {
      throw Refused(_message(body) ?? 'خطأ في الخادم ($status)');
    }
    return ((body as Map)['items'] as List).cast<Map>();
  }
}

const _quickReplayed = 'plans_and_logs_replayed_for_quick';
const _plansReplayedForRemovals = 'plans_replayed_for_removals';

SyncRecord? parseRemote(SyncKind kind, Map item) {
  final uuid = item['uuid'], device = item['device'];
  final createdAt = item['created_at'];
  if (uuid is! String || device is! String || createdAt is! num) return null;
  if (kind == SyncKind.plan || kind == SyncKind.dayLog) {
    final fields = <String, Object?>{
      'kind': item['kind'],
      'data': item['data'],
      if (kind == SyncKind.dayLog) 'date': item['date'],
    };
    return validWird(kind.collection, fields)
        ? SyncRecord(kind, uuid, device, createdAt.toInt(), fields)
        : null;
  }
  final Map<String, Object?> fields = switch (kind) {
    SyncKind.word => {
      'word': item['word'],
      'black': item['black'] == true,
      'counted': item['counted'] == true,
    },
    SyncKind.mark => {
      'word': item['word'],
      'kind': item['kind'],
      'style': item['style'] ?? '',
      'color': item['color'] ?? '',
    },
    SyncKind.plan || SyncKind.dayLog => throw StateError('handled above'),
    SyncKind.bookmark => {
      'page': item['page'] is num ? (item['page'] as num).toInt() : null,
      'saved': item['saved'] == true,
    },
  };
  return SyncRecord(kind, uuid, device, createdAt.toInt(), fields);
}

class SyncEngine extends ChangeNotifier {
  SyncEngine(
    this.local,
    this.api, {
    Stream<bool>? online,
    this.poll = const Duration(seconds: 60),
    this.settle = const Duration(seconds: 3),
    this.pageSize = 200,
  }) : _online = online ?? _connectivity();

  final SyncLocal local;
  final PocketBaseApi api;
  final Duration? poll;
  final Duration settle;
  final int pageSize;
  final Stream<bool> _online;
  StreamSubscription<bool>? _onlineSubscription;
  StreamSubscription<void>? _localSubscription;
  Timer? _pollTimer;
  Timer? _settleTimer;
  int _generation = 0;
  Future<void>? _running;
  bool _again = false;

  bool foreground = true;
  bool syncing = false;
  int waiting = 0;
  SyncProblem? problem;

  static Stream<bool> _connectivity() => Connectivity().onConnectivityChanged
      .map((results) => results.any((r) => r != ConnectivityResult.none));

  String? get email => local.syncValue('email');
  bool get signedIn => local.syncValue('token') != null;
  DateTime? get lastSync {
    final value = int.tryParse(local.syncValue('last_sync') ?? '');
    return value == null ? null : DateTime.fromMillisecondsSinceEpoch(value);
  }

  Future<void> start() async {
    var wasOnline = true;
    _onlineSubscription = _online.listen((online) {
      if (online && !wasOnline) unawaited(sync());
      wasOnline = online;
    });
    _localSubscription = local.localChanges.listen((_) => localChanged());
    if (poll != null) {
      _pollTimer = Timer.periodic(poll!, (_) {
        if (foreground) unawaited(sync());
      });
    }
    await _countWaiting();
    await sync();
  }

  void localChanged() {
    unawaited(_countWaiting());
    _settleTimer?.cancel();
    _settleTimer = Timer(settle, () => unawaited(sync()));
  }

  Future<void> _countWaiting() async {
    waiting = await local.pendingCount();
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _check(int generation) {
    if (generation != _generation) throw const _Stale();
  }

  Future<bool> register(
    String code,
    String name,
    String email,
    String password,
  ) {
    if (local.syncValue('owner') != null) throw const OtherAccount();
    return api.register(code, name, email, password);
  }

  Future<void> signIn(String email, String password) async {
    final session = await api.signIn(email.trim(), password);
    final owner = local.syncValue('owner');
    if (owner != null && owner != session.user) throw const OtherAccount();
    _generation++;
    final changedAccount = owner == null;
    await local.saveSyncValues({
      'token': session.token,
      'token_at': '${DateTime.now().millisecondsSinceEpoch}',
      'email': session.email,
      'owner': session.user,
      if (changedAccount) ...{
        for (final kind in SyncKind.values) 'cursor_${kind.name}': null,
        'last_sync': null,
      },
    });
    problem = null;
    await _countWaiting();
    unawaited(sync());
  }

  Future<void> signOut() async {
    _generation++;
    await local.saveSyncValues({'token': null, 'token_at': null});
    problem = null;
    _notify();
  }

  void halt() {
    _halted = true;
    _generation++;
    _pollTimer?.cancel();
    _settleTimer?.cancel();
  }

  void resume() => _halted = false;

  Future<void> sync() {
    if (_disposed || _halted) return Future.value();
    if (_running != null) {
      _again = true;
      return _running!;
    }
    return _running = _loop().whenComplete(() => _running = null);
  }

  Future<void> _loop() async {
    do {
      _again = false;
      await _once();
    } while (_again && signedIn && !_disposed && !_halted);
  }

  Future<void> _once() async {
    final token = local.syncValue('token'), owner = local.syncValue('owner');
    if (token == null || owner == null) return;
    final generation = _generation;
    syncing = true;
    _notify();
    try {
      var current = token;
      final refreshedAt = int.tryParse(local.syncValue('token_at') ?? '') ?? 0;
      final now = DateTime.now().millisecondsSinceEpoch;
      if (now - refreshedAt > const Duration(hours: 12).inMilliseconds) {
        current = (await api.refresh(token)).token;
        _check(generation);
        await local.saveSyncValues({'token': current, 'token_at': '$now'});
      }
      SyncProblem? refused;
      for (final kind in SyncKind.values) {
        try {
          await _push(kind, current, owner, generation);
        } on Refused catch (error) {
          refused = error;
        }
      }
      if (local.syncValue(_plansReplayedForRemovals) == null) {
        await local.saveSyncValues({
          'cursor_${SyncKind.plan.name}': null,
          _plansReplayedForRemovals: '1',
        });
      }
      if (local.syncValue(_quickReplayed) == null) {
        await local.saveSyncValues({
          'cursor_${SyncKind.plan.name}': null,
          'cursor_${SyncKind.dayLog.name}': null,
          _quickReplayed: '1',
        });
      }
      for (final kind in SyncKind.values) {
        await _pull(kind, current, generation);
      }
      _check(generation);
      await local.saveSyncValues({
        'last_sync': '${DateTime.now().millisecondsSinceEpoch}',
      });
      problem = refused;
    } on _Stale {
      return;
    } on SignedOut catch (error) {
      if (generation == _generation) {
        _generation++;
        await local.saveSyncValues({'token': null, 'token_at': null});
        problem = error;
      }
    } on SyncProblem catch (error) {
      if (generation == _generation) problem = error;
    } catch (_) {
      if (generation == _generation) {
        problem = const Refused('تعذرت المزامنة، ستتم المحاولة مجددًا');
      }
    } finally {
      syncing = false;
      await _countWaiting();
    }
  }

  Future<void> _push(
    SyncKind kind,
    String token,
    String owner,
    int generation,
  ) async {
    while (true) {
      final batch = await local.pendingUploads(kind, limit: pageSize);
      if (batch.isEmpty) return;
      for (final record in batch) {
        _check(generation);
        final serverTime = await api.create(token, kind.collection, {
          'user': owner,
          'uuid': record.uuid,
          'device': record.device,
          'created_at': record.createdAt,
          ...record.fields,
        });
        _check(generation);
        await local.markUploaded(record, serverTime: serverTime);
      }
    }
  }

  Future<void> _pull(SyncKind kind, String token, int generation) async {
    final key = 'cursor_${kind.name}';
    var cursor = int.tryParse(local.syncValue(key) ?? '') ?? 0;
    while (true) {
      _check(generation);
      final items = await api.listAfter(
        token,
        kind.collection,
        cursor,
        pageSize,
      );
      _check(generation);
      if (items.isEmpty) return;
      final records = <SyncRecord>[];
      for (final item in items) {
        final record = parseRemote(kind, item);
        if (record != null) records.add(record);
        final seq = item['seq'];
        if (seq is num && seq.toInt() > cursor) cursor = seq.toInt();
      }
      await local.applyRemote(records, metadata: {key: '$cursor'});
      if (items.length < pageSize) return;
    }
  }

  bool _disposed = false;
  bool _halted = false;

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    _pollTimer?.cancel();
    _settleTimer?.cancel();
    unawaited(_onlineSubscription?.cancel());
    unawaited(_localSubscription?.cancel());
    super.dispose();
  }
}

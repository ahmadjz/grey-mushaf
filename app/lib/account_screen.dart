import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'settings_about.dart';
import 'sync.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({
    super.key,
    required this.engine,
    this.popOnSignIn = true,
    this.appDownload = false,
    this.launcher = defaultWebsiteLauncher,
  });
  final SyncEngine engine;
  final bool popOnSignIn;
  final bool appDownload;
  final WebsiteLauncher launcher;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

enum _AccountMode { signIn, signUp, reset }

class _AccountScreenState extends State<AccountScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  _AccountMode _mode = _AccountMode.signIn;
  bool _busy = false;
  String? _signupNotice;
  String? _message;

  @override
  void dispose() {
    for (final controller in [_email, _password, _name]) {
      controller.dispose();
    }
    super.dispose();
  }

  String get _address => _email.text.trim();

  Future<void> _openDownload() async {
    var opened = false;
    try {
      opened = await widget.launcher(
        Uri.parse('https://mushaf.ahmadjz.tech/app'),
        LaunchMode.externalApplication,
      );
    } catch (_) {}
    if (!opened && mounted) setState(() => _message = 'تعذر فتح الرابط');
  }

  bool get _bound => widget.engine.local.syncValue('owner') != null;

  Future<void> _run(Future<String?> Function() action) async {
    if (_address.isEmpty) {
      setState(() => _message = 'أدخل بريدك الإلكتروني');
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    String? message;
    try {
      message = await action();
    } on SyncProblem catch (error) {
      message = error.message;
    } catch (_) {
      message = 'تعذر إتمام الطلب، حاول مجددًا';
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = message;
    });
  }

  void _switch(_AccountMode mode) => setState(() {
    _mode = mode;
    _message = null;
  });

  Future<void> _submit() => _run(() async {
    switch (_mode) {
      case _AccountMode.signIn:
        await _signIn();
        return null;
      case _AccountMode.signUp:
        if (_password.text.runes.length < 8) {
          return 'كلمة المرور يجب أن تكون 8 أحرف على الأقل';
        }
        final sent = await widget.engine.register(
          _name.text,
          _address,
          _password.text,
        );
        _signupNotice = sent
            ? 'تم إنشاء الحساب، وأرسلنا رسالة تأكيد البريد. التأكيد اختياري ويمكنك القراءة والمزامنة الآن. تحقق من مجلد الرسائل غير المرغوب فيها.'
            : 'تم إنشاء الحساب، وتعذر إرسال رسالة تأكيد البريد. التأكيد اختياري ويمكنك القراءة والمزامنة الآن. أعد إرسالها من الإعدادات.';
        // If automatic login fails, the next submit retries login, never signup.
        _mode = _AccountMode.signIn;
        if (!mounted) return null;
        await _signIn();
        return null;
      case _AccountMode.reset:
        await widget.engine.api.requestPasswordReset(_address);
        return 'إن كان لهذا البريد حساب، فستصلك رسالة لتعيين كلمة مرور جديدة. تحقق من مجلد الرسائل غير المرغوب فيها.';
    }
  });

  Future<void> _signIn() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.engine.signIn(_address, _password.text);
    } catch (_) {
      if (mounted && _signupNotice != null) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(_signupNotice!),
            duration: const Duration(seconds: 12),
          ),
        );
      }
      rethrow;
    }
    if (_signupNotice case final notice?) {
      messenger.showSnackBar(
        SnackBar(content: Text(notice), duration: const Duration(seconds: 12)),
      );
      _signupNotice = null;
    }
    if (mounted && widget.popOnSignIn) Navigator.pop(context);
  }

  Widget _field(
    String key,
    TextEditingController controller,
    String label, {
    bool password = false,
    bool email = false,
    bool latin = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      key: ValueKey(key),
      controller: controller,
      enabled: !_busy,
      textDirection: email || latin || password ? TextDirection.ltr : null,
      keyboardType: email ? TextInputType.emailAddress : TextInputType.text,
      autofillHints: email
          ? const [AutofillHints.email]
          : password
          ? const [AutofillHints.password]
          : null,
      obscureText: password,
      decoration: InputDecoration(
        labelText: label,
        helperText: password && _mode == _AccountMode.signUp
            ? '8 أحرف على الأقل'
            : null,
      ),
      onSubmitted: password ? (_) => unawaited(_submit()) : null,
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.engine,
    builder: (context, _) {
      if (widget.engine.signedIn) {
        return _SignedInAccount(engine: widget.engine);
      }
      final title = switch (_mode) {
        _AccountMode.signIn => 'الحساب',
        _AccountMode.signUp => 'إنشاء حساب',
        _AccountMode.reset => 'نسيت كلمة المرور',
      };
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_mode != _AccountMode.signIn)
                TextButton(
                  onPressed: _busy ? null : () => _switch(_AccountMode.signIn),
                  child: const Text('العودة لتسجيل الدخول'),
                ),
              if (_mode == _AccountMode.signUp) ...[
                _field('account-name', _name, 'الاسم'),
              ],
              _field('account-email', _email, 'البريد الإلكتروني', email: true),
              if (_mode != _AccountMode.reset)
                _field(
                  'account-password',
                  _password,
                  'كلمة المرور',
                  password: true,
                ),
              if (_message != null)
                Semantics(
                  liveRegion: true,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(_message!),
                  ),
                ),
              FilledButton(
                onPressed: _busy || (_mode == _AccountMode.signUp && _bound)
                    ? null
                    : _submit,
                child: Text(switch (_mode) {
                  _AccountMode.signIn => 'تسجيل الدخول',
                  _AccountMode.signUp => 'إنشاء الحساب',
                  _AccountMode.reset => 'إرسال رابط الاستعادة',
                }),
              ),
              if (_mode == _AccountMode.signIn) ...[
                TextButton(
                  onPressed: _busy || _bound
                      ? null
                      : () => _switch(_AccountMode.signUp),
                  child: const Text('إنشاء حساب'),
                ),
                if (_bound) Text(const OtherAccount().message),
                TextButton(
                  onPressed: _busy ? null : () => _switch(_AccountMode.reset),
                  child: const Text('نسيت كلمة المرور'),
                ),
              ],
              if (_busy) const LinearProgressIndicator(),
              if (widget.appDownload)
                TextButton(
                  onPressed: () => unawaited(_openDownload()),
                  child: const Text('تحميل تطبيق أندرويد'),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _SignedInAccount extends StatelessWidget {
  const _SignedInAccount({required this.engine});
  final SyncEngine engine;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('الحساب')),
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: Text(engine.email ?? '', textDirection: TextDirection.ltr),
    ),
  );
}

class _EmailConfirmation extends StatefulWidget {
  const _EmailConfirmation({super.key, required this.engine});
  final SyncEngine engine;
  @override
  State<_EmailConfirmation> createState() => _EmailConfirmationState();
}

class _EmailConfirmationState extends State<_EmailConfirmation>
    with WidgetsBindingObserver {
  bool? _verified;
  bool _sending = false;
  String? _message;
  int _revision = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_refresh());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_refresh());
  }

  Future<void> _refresh() async {
    final revision = ++_revision;
    final token = widget.engine.local.syncValue('token');
    final user = widget.engine.local.syncValue('owner');
    if (token == null || user == null) return;
    try {
      final verified = await widget.engine.api.emailVerified(token, user);
      if (!mounted ||
          revision != _revision ||
          widget.engine.local.syncValue('token') != token) {
        return;
      }
      setState(() {
        _verified = verified;
        _message = null;
      });
    } catch (_) {
      if (!mounted ||
          revision != _revision ||
          widget.engine.local.syncValue('token') != token) {
        return;
      }
      setState(() => _message = 'تعذر تحميل حالة البريد، حاول مجددًا');
    }
  }

  Future<void> _send() async {
    final token = widget.engine.local.syncValue('token');
    final email = widget.engine.email;
    if (token == null || email == null) return;
    setState(() {
      _sending = true;
      _message = null;
    });
    String message;
    try {
      await widget.engine.api.requestVerification(email);
      message = 'أرسلنا رسالة تأكيد البريد. التأكيد اختياري. تحقق من مجلد الرسائل غير المرغوب فيها.';
    } catch (_) {
      message = 'تعذر إرسال رسالة التأكيد، حاول مجددًا';
    }
    if (!mounted) return;
    setState(() {
      _sending = false;
      _message = message;
    });
  }

  @override
  Widget build(BuildContext context) => ListTile(
    key: const ValueKey('email-confirmation'),
    leading: Icon(
      _verified == true ? Icons.verified_outlined : Icons.email_outlined,
    ),
    title: Text(
      _verified == true
          ? 'البريد الإلكتروني مؤكّد'
          : _verified == false
          ? 'تأكيد البريد الإلكتروني'
          : 'حالة البريد الإلكتروني',
    ),
    subtitle: Text(
      _message ??
          (_verified == true
              ? 'تم تأكيد بريدك الإلكتروني'
              : 'التأكيد اختياري؛ القراءة والمزامنة متاحتان الآن'),
    ),
    onTap: _sending || _verified == true
        ? null
        : () => unawaited(_verified == false ? _send() : _refresh()),
    trailing: _sending ? const CircularProgressIndicator() : null,
  );
}

String syncSummary(SyncEngine engine, DateTime now) {
  final last = engine.lastSync;
  String time(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  const months = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];
  final when = last == null
      ? 'لم تتم المزامنة بعد'
      : last.year == now.year && last.month == now.month && last.day == now.day
      ? 'آخر مزامنة ${time(last)}'
      : 'آخر مزامنة ${last.day} ${months[last.month - 1]} ${time(last)}';
  final waiting = switch (engine.waiting) {
    0 => 'لا توجد تغييرات معلقة',
    1 => 'تغيير واحد معلق',
    final n => '$n تغييرات معلقة',
  };
  return '$when · $waiting';
}

class SyncSettings extends StatelessWidget {
  const SyncSettings({super.key, required this.engine, required this.theme});
  final SyncEngine engine;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: engine,
    builder: (context, _) {
      final problem = engine.problem?.message;
      if (!engine.signedIn) {
        return ListTile(
          key: const ValueKey('account-row'),
          leading: const Icon(Icons.account_circle_outlined),
          title: const Text('الحساب'),
          subtitle: Text(problem ?? 'لم تسجل الدخول · المزامنة متوقفة'),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => Theme(
                data: theme,
                child: AccountScreen(engine: engine),
              ),
            ),
          ),
        );
      }
      return Column(
        children: [
          ListTile(
            key: const ValueKey('account-row'),
            leading: const Icon(Icons.account_circle),
            title: const Text('الحساب'),
            subtitle: Text(engine.email ?? ''),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => Theme(
                  data: theme,
                  child: AccountScreen(engine: engine),
                ),
              ),
            ),
            trailing: TextButton(
              onPressed: () => unawaited(engine.signOut()),
              child: const Text('تسجيل الخروج'),
            ),
          ),
          _EmailConfirmation(
            key: ValueKey(engine.local.syncValue('owner')),
            engine: engine,
          ),
          ListTile(
            key: const ValueKey('sync-now'),
            leading: const Icon(Icons.sync),
            title: const Text('مزامنة الآن'),
            subtitle: Text(
              [syncSummary(engine, DateTime.now()), ?problem].join('\n'),
            ),
            trailing: engine.syncing
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : null,
            onTap: engine.syncing ? null : () => unawaited(engine.sync()),
          ),
        ],
      );
    },
  );
}

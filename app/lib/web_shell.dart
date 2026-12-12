import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class WebShell extends StatefulWidget {
  const WebShell({super.key, required this.openReader});
  final Future<Widget> Function() openReader;

  @override
  State<WebShell> createState() => _WebShellState();
}

class _WebShellState extends State<WebShell> {
  Future<Widget>? _readerLoad;
  Widget? _reader;
  String? _problem;
  @override
  void initState() {
    super.initState();
    _loadReader();
  }

  void _loadReader() {
    if (_reader != null || _readerLoad != null || _problem != null) return;
    final load = _readerLoad = widget.openReader();
    load.then(
      (reader) {
        if (!mounted || _readerLoad != load) return;
        setState(() => _reader = reader);
      },
      onError: (Object _) {
        if (!mounted || _readerLoad != load) return;
        setState(() {
          _readerLoad = null;
          _problem = "تعذر تحميل المصحف";
        });
      },
    );
  }

  void _retry() {
    rootBundle.clear();
    setState(() => _problem = null);
    _loadReader();
  }

  @override
  Widget build(BuildContext context) {
    if (_reader case final reader?) return reader;
    if (_problem case final problem?) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(problem),
              TextButton(
                onPressed: _retry,
                child: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      );
    }
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

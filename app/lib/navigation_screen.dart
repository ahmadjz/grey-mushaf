import 'dart:async';

import 'package:flutter/material.dart';

import 'bookmarks.dart';
import 'mushaf_index.dart';
import 'quran_index.dart';
import 'reader_menu.dart';

typedef NavTarget = ({int page, int? surah, int? ayah});

NavTarget pageTarget(int page) => (page: page, surah: null, ayah: null);

sealed class NavigationResult {
  const NavigationResult();
}

class NavigationPage extends NavigationResult {
  const NavigationPage(this.target);
  final NavTarget target;
}

class NavigationAction extends NavigationResult {
  const NavigationAction(this.action);
  final ReaderMenuAction action;
}

class NavigationScreen extends StatefulWidget {
  const NavigationScreen({
    super.key,
    required this.index,
    this.store,
    required this.onSearch,
    required this.onSettings,
    required this.hasWird,
  });
  final QuranIndex index;
  final NavigationStore? store;
  final Future<NavTarget?> Function() onSearch;
  final Future<void> Function() onSettings;
  final bool hasWird;

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  final _removing = <int>{};
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  bool _searching = false;

  Future<void> _search() async {
    if (_searching) return;
    _searching = true;
    try {
      final target = await widget.onSearch();
      if (target != null && mounted) {
        Navigator.pop(context, NavigationPage(target));
      }
    } finally {
      _searching = false;
    }
  }

  void _menu(String item) {
    final action = ReaderMenuAction.values.byName(item);
    if (action == ReaderMenuAction.settings) {
      unawaited(widget.onSettings());
    } else {
      Navigator.pop(context, NavigationAction(action));
    }
  }

  Future<void> _remove(int page) async {
    final store = widget.store;
    if (store == null || !_removing.add(page)) return;
    final action = BookmarkAction(page, false);
    Future<void> attempt() async {
      try {
        await store.saveBookmarks([action]);
      } catch (_) {
        if (!mounted) return;
        setState(() => _removing.remove(page));
        _messenger.currentState?.showSnackBar(
          SnackBar(
            content: const Text("تعذر حفظ العلامة"),
            action: SnackBarAction(
              label: 'إعادة المحاولة',
              onPressed: () => unawaited(_remove(page)),
            ),
          ),
        );
        return;
      }
      if (mounted) setState(() => _removing.remove(page));
    }

    await attempt();
  }

  List<Widget> _surahRows(BuildContext context) {
    final index = widget.index;
    final muted = Theme.of(context).colorScheme.surfaceContainerHighest;
    final rows = <Widget>[];
    var juz = 1;
    for (var surah = 1; surah <= 114; surah++) {
      final page = index.surahPage(surah);
      while (juz <= 30 && index.juzPage(juz) <= page) {
        final juzPage = index.juzPage(juz);
        rows.add(
          ListTile(
            key: ValueKey('juz-$juz'),
            tileColor: muted,
            dense: true,
            title: Text('الجزء $juz'),
            trailing: Text(juzPage.toString()),
            onTap: () =>
                Navigator.pop(context, NavigationPage(pageTarget(juzPage))),
          ),
        );
        juz++;
      }
      final count = index.ayahCount(surah);
      rows.add(
        ListTile(
          key: ValueKey('surah-$surah'),
          leading: SizedBox(
            width: 32,
            child: Center(child: Text(surah.toString())),
          ),
          title: Text('سورة ${surahNames[surah - 1]}'),
          subtitle: Text(
            '${medinanSurahs.contains(surah) ? 'مدنية' : 'مكية'} - $count آيات',
          ),
          trailing: Text(page.toString()),
          onTap: () => Navigator.pop(context, NavigationPage(pageTarget(page))),
        ),
      );
    }
    return rows;
  }

  Widget _bookmarks(BuildContext context) {
    final saved = widget.store?.bookmarkSavedAt ?? const <int, int>{};
    final pages = saved.keys.toList()
      ..sort((a, b) => saved[b]!.compareTo(saved[a]!));
    if (pages.isEmpty) {
      return const Center(child: Text('لا توجد علامات'));
    }
    return ListView(
      children: [
        for (final page in pages)
          ListTile(
            key: ValueKey('bookmark-$page'),
            leading: const Icon(Icons.bookmark),
            title: Text('صفحة $page'),
            subtitle: Text(
              'سورة ${surahNames[widget.index.place(page).surah - 1]}، جزء ${widget.index.place(page).juz}',
            ),
            trailing: IconButton(
              tooltip: 'إزالة العلامة',
              icon: const Icon(Icons.delete_outline),
              onPressed: _removing.contains(page)
                  ? null
                  : () => unawaited(_remove(page)),
            ),
            onTap: () =>
                Navigator.pop(context, NavigationPage(pageTarget(page))),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: ScaffoldMessenger(
      key: _messenger,
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            centerTitle: false,
            title: const Text('القرآن الكريم'),
            actions: [
              IconButton(
                tooltip: 'الصفحة الأخيرة',
                icon: const Icon(Icons.menu_book_outlined),
                onPressed: () => Navigator.pop(context),
              ),
              IconButton(
                tooltip: 'بحث',
                icon: const Icon(Icons.search),
                onPressed: () => unawaited(_search()),
              ),
              PopupMenuButton<String>(
                tooltip: 'القائمة',
                onSelected: _menu,
                itemBuilder: (_) => [
                  for (final action in ReaderMenuAction.values)
                    if (action != ReaderMenuAction.wird || widget.hasWird)
                      readerMenuItem(action),
                ],
              ),
            ],
            bottom: const TabBar(
              tabs: [
                Tab(text: 'السور'),
                Tab(text: 'العلامات'),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              ListView(children: _surahRows(context)),
              _bookmarks(context),
            ],
          ),
        ),
      ),
    ),
  );
}

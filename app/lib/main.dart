import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart' show databaseFactory;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'account_screen.dart';
import 'bookmarks.dart';
import 'flat_ink.dart';
import 'page_ink.dart';
import 'page_slider.dart';
import 'bundle_metrics.dart';

import 'package:http/http.dart' as http;

import 'app_updates.dart';
import 'mushaf_bundle.dart';
import 'mutashabihat.dart';
import 'mutashabihat_screen.dart';
import 'loaded_page_controller.dart';
import 'heading_ink.dart';
import 'mushaf_index.dart';
import 'navigation_screen.dart';
import 'quick_jump.dart';
import 'quran_index.dart';
import 'reveal_store.dart';
import 'search_screen.dart';
import 'settings_about.dart';
import 'sync.dart';
import 'sync_local.dart';
import 'update_screens.dart';
import 'reader_settings.dart';
import 'reader_menu.dart';
import 'web_shell.dart';
import 'word_marks.dart';
import 'wird_screen.dart';
import 'wird_planner.dart';
import 'wird_highlight.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if (kIsWeb) databaseFactory = databaseFactoryFfiWeb;
    final store = await SqliteRevealStore.open(
      databasePath: kIsWeb ? 'reveals.db' : null,
    );
    final sync = SyncEngine(store, PocketBaseApi(syncServer));
    Future<Widget> openReader() async {
      final bundle = await MushafBundle.open(near: store.lastPage);
      final index = await QuranIndex.load(rootBundle);
      final eInk = await isEInkDevice();
      final mutashabihat = await MutashabihatRepository.open();
      unawaited(mutashabihat.check());
      return Reader(
        pages: bundle.pages,
        bundle: bundle,
        store: store,
        settings: store,
        toolbarSettings: store,
        navigation: store,
        index: index,
        loadSearch: () => SearchIndex.load(rootBundle),
        mutashabihat: mutashabihat,
        eInk: eInk,
        sync: sync,
      );
    }

    final home = kIsWeb
        ? WebShell(openReader: openReader)
        : await openReader();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      debugPrint('READER_FIRST_FRAME ${DateTime.now().millisecondsSinceEpoch}');
    });
    final navigator = GlobalKey<NavigatorState>();
    final updates = kIsWeb
        ? null
        : AppUpdates(
            readVersion: readAppVersion,
            loadConfig: serverConfig(syncServer, http.Client()),
          );
    Future<void> startSync() => sync.start().catchError(
      (Object error) => debugPrint('Sync could not start: $error'),
    );
    if (updates == null) {
      unawaited(startSync());
    } else {
      sync.halt();
      updates.addListener(() {
        if (updates.isRequired) sync.halt();
      });
      unawaited(
        updates.firstCheck.then((_) {
          if (updates.isRequired) return null;
          sync.resume();
          return startSync();
        }),
      );
    }
    runApp(
      MaterialApp(
        navigatorKey: navigator,
        builder: updates == null
            ? null
            : (context, child) => UpdateGate(
                updates: updates,
                offers: store,
                navigatorKey: navigator,
                child: child!,
              ),
        title: 'مصحف التثبيت',
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          fontFamily: 'Tajawal',
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.grey),
        ),
        home: home,
      ),
    );
  } catch (error) {
    runApp(
      MaterialApp(
        title: 'مصحف التثبيت',
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: ThemeData(fontFamily: 'Tajawal'),
        home: Scaffold(
          body: Center(child: const Text('تعذر فتح المصحف، أعد تشغيل التطبيق')),
        ),
      ),
    );
  }
}

Future<bool> isEInkDevice() async {
  try {
    return await const MethodChannel('tech.ahmadjz.greymushaf/reader')
            .invokeMethod<bool>('isEInk') ??
        false;
  } on MissingPluginException {
    return false;
  }
}

Future<List<Map<String, dynamic>>> loadPages() async {
  final numbers = jsonDecode(
    await rootBundle.loadString('assets/mushaf/pages.json'),
  ) as List;
  final fonts = jsonDecode(
    await rootBundle.loadString('assets/mushaf/fonts.json'),
  ) as List;
  for (final filename in fonts.cast<String>()) {
    final family = filename == 'surah-name-v4.ttf'
        ? 'surah-name-v4'
        : 'mushaf-${filename.substring(1, filename.length - 4)}';
    await (FontLoader(
      family,
    )..addFont(rootBundle.load('assets/mushaf/$filename'))).load();
  }
  final drawings = <String, Map<String, dynamic>>{};
  final pages = <Map<String, dynamic>>[];
  for (final number in numbers) {
    final page = jsonDecode(
      await rootBundle.loadString('assets/mushaf/$number.json'),
    ) as Map<String, dynamic>;
    for (final line in page['lines'] as List) {
      final heading = line['heading'] as Map<String, dynamic>?;
      if (heading?['kind'] == 'wide') {
        final asset = heading!['asset'] as String;
        drawings[asset] ??= jsonDecode(
          await rootBundle.loadString('assets/mushaf/$asset'),
        ) as Map<String, dynamic>;
        heading['drawing'] = drawings[asset];
      }
    }
    pages.add(page);
  }
  return pages;
}

class Reader extends StatefulWidget {
  const Reader({
    super.key,
    required this.pages,
    required this.store,
    this.onMeasureWord,
    this.settings,
    this.toolbarSettings,
    this.bundle,
    this.navigation,
    this.index,
    this.loadSearch,
    this.mutashabihat,
    this.eInk = false,
    this.web = kIsWeb,
    this.sync,
    this.websiteLauncher,
    this.wird,
    this.loadWird,
  });
  final WirdRepository? wird;
  final Future<QuranWords> Function()? loadWird;
  final WebsiteLauncher? websiteLauncher;
  final bool eInk;
  final bool web;
  final SyncEngine? sync;
  final MushafBundle? bundle;
  final NavigationStore? navigation;
  final QuranIndex? index;
  final Future<SearchIndex?> Function()? loadSearch;
  final MutashabihatRepository? mutashabihat;
  final RevealStore store;
  final ReaderSettings? settings;
  final ToolbarSettings? toolbarSettings;
  final VoidCallback? onMeasureWord;
  final List<Map<String, dynamic>> pages;

  @override
  State<Reader> createState() => _ReaderState();
}

class _ReaderState extends State<Reader> with WidgetsBindingObserver {
  static const _platform = MethodChannel('tech.ahmadjz.greymushaf/reader');
  bool _barsVisible = false;
  Timer? _barsHideTimer;
  int _barsApplyGeneration = 0;
  ModalRoute<dynamic>? _readerRoute;
  bool _readerRouteCurrent = true;
  bool _barsHideDue = false;
  AppLifecycleState _lifecycle = AppLifecycleState.resumed;
  final _readerPointers = <int>{};
  final _pageSlider = GlobalKey<PageSliderState>();

  bool get _barsCanHide =>
      mounted &&
      _lifecycle == AppLifecycleState.resumed &&
      _barsVisible &&
      _readerRoute?.isCurrent != false &&
      !_stripOpen;

  void _restartBarsCountdown() {
    _barsHideTimer?.cancel();
    _barsHideDue = false;
    if (!_barsCanHide) return;
    _barsHideTimer = Timer(const Duration(seconds: 10), () {
      if (!_barsCanHide) return;
      _barsHideDue = true;
      _hideExpiredBars();
    });
  }

  void _hideExpiredBars() {
    if (_barsHideDue && _barsCanHide && _readerPointers.isEmpty) {
      _changeBars(false);
    }
  }

  void _readerPointerDown(PointerDownEvent event) {
    _holdReaderPointer(event.pointer);
  }

  void _holdReaderPointer(int pointer) => _readerPointers.add(pointer);

  void _barPointerDown(PointerDownEvent event) {
    _readerPointerDown(event);
    _restartBarsCountdown();
  }

  void _readerPointerEnd(PointerEvent event) {
    _releaseReaderPointer(event.pointer);
  }

  void _releaseReaderPointer(int pointer) {
    _readerPointers.remove(pointer);
    // Let tap activation run before an expired press changes the layout.
    scheduleMicrotask(_hideExpiredBars);
  }

  void _changeBars(bool visible) {
    setState(() => _barsVisible = visible);
    if (!visible) _pageSlider.currentState?.cancelDrag();
    _restartBarsCountdown();
    unawaited(_setBars());
  }

  void _setStripOpen(bool open) {
    setState(() => _stripOpen = open);
    if (open) _pageSlider.currentState?.cancelDrag();
    _restartBarsCountdown();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // All routes above the reader cover it, including UpdateGate's dialog and
    // nested screens. isCurrent changes at pop initiation, before transition end.
    _readerRoute = ModalRoute.of(context);
    final current = _readerRoute?.isCurrent ?? true;
    if (current != _readerRouteCurrent) {
      _readerRouteCurrent = current;
      if (!current) _pageSlider.currentState?.cancelDrag();
      _restartBarsCountdown();
    }
  }

  EdgeInsets _cutout = EdgeInsets.zero;
  double _statusTop = 0;
  late int _greyLevel;
  late int _darkLevel;
  bool _darkMode = false;
  late bool _blackWhite;
  Color get _background => _darkMode ? Colors.black : Colors.white;
  Color get _foreground => _darkMode ? Colors.white : Colors.black;
  Color get _barSurface => _darkMode ? const Color(0xFF181818) : Colors.white;
  int get _activeLevel => _darkMode ? _darkLevel : _greyLevel;
  Color get _dim =>
      Color.fromARGB(255, _activeLevel, _activeLevel, _activeLevel);
  Color _markInk(MarkColor colour) =>
      _blackWhite ? _foreground : colour.paint(_foreground);
  ColorScheme get _scheme {
    final scheme = ColorScheme.fromSeed(
      seedColor: Colors.grey,
      dynamicSchemeVariant: _blackWhite
          ? DynamicSchemeVariant.monochrome
          : DynamicSchemeVariant.tonalSpot,
      brightness: _darkMode ? Brightness.dark : Brightness.light,
    );
    if (!_blackWhite) return scheme;
    return scheme.copyWith(
      error: scheme.onSurface,
      onError: scheme.surface,
      errorContainer: scheme.surfaceContainerHighest,
      onErrorContainer: scheme.onSurface,
    );
  }

  // Capture the platform typography before applying the UI family, including
  // its fallback chain. The whole printed header and footer keep this style.
  late final _chromeTextStyle = ThemeData().textTheme.bodyMedium!;

  ThemeData get _theme => ThemeData(
    fontFamily: 'Tajawal',
    colorScheme: _scheme,
    snackBarTheme: SnackBarThemeData(
      backgroundColor: _darkMode ? const Color(0xFF303030) : null,
      contentTextStyle: _darkMode
          ? const TextStyle(fontFamily: 'Tajawal', color: Colors.white)
          : null,
      actionTextColor: _darkMode ? Colors.white : null,
      behavior: SnackBarBehavior.floating,
      insetPadding: EdgeInsets.fromLTRB(
        _cutout.left + _arrowInset + _arrowSize + 8,
        0,
        _cutout.right + _arrowInset + _arrowSize + 8,
        _cutout.bottom + 8,
      ),
    ),
  );

  Future<void> _settingWrites = Future<void>.value();
  final _settingFailures = ValueNotifier<Set<bool>>({});
  bool _settingsOpen = false;
  double _contentWidth = 0;
  static const _headerHeight = 14.0;
  bool get _largeScreen =>
      (MediaQuery.maybeSizeOf(context)?.shortestSide ?? 0) >= 600;
  double? _savedArrowSize;
  double get _arrowSize => _savedArrowSize ?? (_largeScreen ? 72 : 52);
  late bool _pageEdges;
  final _edgeKeys = <int, Set<String>>{};
  bool _pinned(String key) =>
      _pageEdges && (_edgeKeys[_wordPages[key]]?.contains(key) ?? false);
  double get _arrowInset => _largeScreen ? 16 : 0;
  late bool _arrowsShown;
  late final Map<String, Offset> _arrowSpots;
  final _arrowDragOrigins = <String, Offset>{};
  int? _arrowTarget;
  int _arrowTurns = 0;
  Timer? _wheelBurst;
  int _groupCount = 0;
  late final _shownPage = ValueNotifier<int>(
    widget.pages.isEmpty ? 1 : widget.pages[_selected]['page'] as int,
  );
  final _highlight = ValueNotifier<({int page, int surah, int ayah})?>(null);
  final _rangeHighlight = ValueNotifier<AyahRange?>(null);
  Future<QuranWords>? _wirdWords;
  List<List<Map<String, dynamic>>> _groups = const [];
  late final Map<int, int> _bookmarks = {
    ...?widget.navigation?.bookmarkSavedAt,
  };
  bool _bookmarkSaving = false;
  Future<SearchIndex?>? _search;
  _ReaderJump? _requestedJump;
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _saveMessage;
  int? _savedLastPage;
  Set<int>? _flaggedPages;
  int? _normalPage;
  bool _openingFlagged = false;
  int _pagingRevision = 0;

  List<List<Map<String, dynamic>>> _pageGroups(
    bool spread, {
    Set<int>? flagged,
  }) {
    final groups = <List<Map<String, dynamic>>>[];
    for (final page in widget.pages) {
      final number = page['page'] as int;
      final partner = number.isOdd ? number + 1 : number - 1;
      if (flagged != null &&
          !flagged.contains(number) &&
          !(spread && flagged.contains(partner))) {
        continue;
      }
      if (spread &&
          groups.isNotEmpty &&
          number.isEven &&
          groups.last.first['page'] == number - 1) {
        groups.last.add(page);
      } else {
        groups.add([page]);
      }
    }
    return groups;
  }

  Iterable<int> _neighbourPages(
    List<List<Map<String, dynamic>>> groups,
    int index,
  ) sync* {
    for (
      var i = math.max(0, index - 1);
      i <= math.min(groups.length - 1, index + 1);
      i++
    ) {
      for (final page in groups[i]) {
        yield page['page'] as int;
      }
    }
  }

  Future<void> _openFlagged() async {
    if (_openingFlagged || _flaggedPages != null) return;
    _openingFlagged = true;
    try {
      _wirdWords ??= _loadWirdWords().catchError((Object error) {
        _wirdWords = null;
        throw error;
      });
      final quran = await _wirdWords!;
      if (!mounted) return;
      final flagged = <int>{
        for (final word in quran.words)
          if (_projected(wordKey(word.location)).black ||
              !_projected(wordKey(word.location)).marks.isEmpty)
            word.page,
      };
      if (flagged.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('لا توجد صفحات بكلمات معلّمة')),
        );
        return;
      }
      final entry = widget.pages[_selected]['page'] as int;
      final sorted = flagged.toList()..sort();
      final target = sorted.firstWhere(
        (p) => p >= entry,
        orElse: () => sorted.first,
      );
      final spread =
          MediaQuery.sizeOf(context).width > MediaQuery.sizeOf(context).height;
      final groups = _pageGroups(spread, flagged: flagged);
      final group = groups.indexWhere((g) => g.any((p) => p['page'] == target));
      final bundle = widget.bundle;
      if (bundle != null) {
        final loaded = await bundle.loadNear(
          target,
          extraPages: _neighbourPages(groups, group),
        );
        if (!mounted || !loaded) return;
      }
      if (!mounted) return;
      setState(() {
        _normalPage = entry;
        _flaggedPages = flagged;
        _selected = widget.pages.indexWhere((p) => p['page'] == target);
        _requestedJump = null;
        _spread = null;
        _pagingRevision++;
        _highlight.value = null;
        _rangeHighlight.value = null;
      });
      _measureBundle();
      _bundleRevision.value++;
    } catch (_) {
      _showLoadError(() => unawaited(_openFlagged()));
    } finally {
      _openingFlagged = false;
    }
  }

  List<int> get _shownPages => [
    for (final page
        in _groups.isEmpty
            ? const <Map<String, dynamic>>[]
            : _groups[_groupOf(_shownPage.value)])
      page['page'] as int,
  ];

  int _groupOf(int page) =>
      math.max(0, _groups.indexWhere((g) => g.any((p) => p['page'] == page)));

  Future<void> _toggleBookmark() async {
    final store = widget.navigation;
    if (store == null || _bookmarkSaving) return;
    final shown = _shownPages;
    final saved = shown.where(_bookmarks.containsKey).toList();
    final actions = saved.isEmpty
        ? [BookmarkAction(shown.first, true)]
        : [for (final page in saved) BookmarkAction(page, false)];
    await _saveBookmarks(actions);
  }

  Future<void> _saveBookmarks(List<BookmarkAction> actions) async {
    final store = widget.navigation!;
    setState(() => _bookmarkSaving = true);
    try {
      await store.saveBookmarks(actions);
      if (!mounted) return;
      setState(() {
        _bookmarks
          ..clear()
          ..addAll(store.bookmarkSavedAt);
      });
    } catch (_) {
      _showSaveFailure(
        'العلامة',
        retry: () => unawaited(_saveBookmarks(actions)),
      );
    } finally {
      if (mounted) setState(() => _bookmarkSaving = false);
    }
  }

  void _saveLastPage(int page) {
    if (_flaggedPages != null) return;
    final store = widget.navigation;
    if (store == null || page == _savedLastPage) return;
    _savedLastPage = page;
    unawaited(
      store.saveLastPage(page).catchError((Object _) {
        if (_savedLastPage == page) _savedLastPage = null;
      }),
    );
  }

  Future<void> _goTo(
    NavTarget? target, {
    AyahRange? range,
    bool fromSlider = false,
  }) async {
    if (target == null || !mounted || _groups.isEmpty) return;
    final selected = widget.pages.indexWhere((p) => p['page'] == target.page);

    if (selected < 0) return;
    if (!fromSlider) _pageSlider.currentState?.clearPendingJump();
    final request = _ReaderJump(target, range);
    if (_flaggedPages != null) {
      _requestedJump = request;
      final bundle = widget.bundle;
      if (bundle != null) {
        try {
          final loaded = await bundle.loadNear(target.page);
          if (!mounted || !identical(_requestedJump, request)) return;
          if (!loaded) {
            _requestedJump = null;
            return;
          }
          _measureBundle();
          _bundleRevision.value++;
        } catch (_) {
          if (!mounted || !identical(_requestedJump, request)) return;
          _requestedJump = null;
          _showLoadError(() => unawaited(_goTo(target, range: range)));
          return;
        }
      }
      setState(() {
        _flaggedPages = null;
        _normalPage = null;
        _selected = selected;
        _requestedJump = null;
        _spread = null;
        _pagingRevision++;
        _arrowTarget = null;
      });
      _rangeHighlight.value = range;
      _highlight.value = target.ayah == null
          ? null
          : (page: target.page, surah: target.surah!, ayah: target.ayah!);
      _saveLastPage(target.page);
      return;
    }
    final group = _groupOf(target.page);
    _rangeHighlight.value = null;
    final ayah = target.ayah;
    _highlight.value = ayah == null
        ? null
        : (page: target.page, surah: target.surah!, ayah: ayah);
    _arrowTarget = null;
    if (group == _groupOf(_shownPage.value)) {
      final controller = _controller;
      if (controller is LoadedPageController) {
        controller.cancelPendingNavigation();
        widget.bundle?.cancelPendingLoads();
        unawaited(_prefetch(target.page));
      }
      _requestedJump = null;
      _selected = selected;
      _rangeHighlight.value = range;
      _saveLastPage(target.page);
      return;
    }
    _requestedJump = request;
    final controller = _controller;
    controller.jumpToPage(group);
    if (controller is LoadedPageController) await controller.pending;
  }

  Future<void> _openNavigation() async {
    final index = widget.index;
    if (index == null) return;
    final result = await Navigator.of(context).push<NavigationResult>(
      MaterialPageRoute(
        builder: (context) => StatefulBuilder(
          builder: (context, updateList) => Theme(
            data: _theme,
            child: NavigationScreen(
              index: index,
              store: widget.navigation,
              hasWird: widget.wird != null || widget.store is SqliteRevealStore,
              onSearch: _searchTarget,
              onSettings: () => _openSettings(
                onChanged: () {
                  if (context.mounted) updateList(() {});
                },
              ),
            ),
          ),
        ),
      ),
    );
    if (!mounted) return;
    setState(() {
      _bookmarks
        ..clear()
        ..addAll(widget.navigation?.bookmarkSavedAt ?? const {});
    });
    switch (result) {
      case NavigationPage(:final target):
        await _goTo(target);
      case NavigationAction(:final action):
        switch (action) {
          case ReaderMenuAction.flagged:
            await _openFlagged();
          case ReaderMenuAction.wird:
            await _openWird();
          case ReaderMenuAction.jump:
            await _openQuickJump();
          case ReaderMenuAction.settings:
            await _openSettings();
        }
      case null:
        break;
    }
  }

  Future<void> _openSearch() async {
    await _goTo(await _searchTarget());
  }

  Future<NavTarget?> _searchTarget() async {
    final index = widget.index;
    if (index == null) return null;
    return Navigator.of(context).push<NavTarget>(
      MaterialPageRoute(
        builder: (context) => Theme(
          data: _theme,
          child: SearchScreen(
            index: index,
            blackWhite: _blackWhite,
            search: _search ??=
                widget.loadSearch?.call() ?? Future<SearchIndex?>.value(),
          ),
        ),
      ),
    );
  }

  Future<QuranWords> _loadWirdWords() async {
    if (widget.loadWird != null) return widget.loadWird!();
    return QuranWords.fromCompact(
      jsonDecode(
        await rootBundle.loadString('assets/index/planner.json', cache: false),
      ) as List,
    );
  }

  Future<void> _openWird() async {
    final repository =
        widget.wird ??
        (widget.store is SqliteRevealStore
            ? StoredWird(widget.store as SqliteRevealStore)
            : null);
    if (repository == null) return;
    // Cache only the compact word index; reader fonts/pages remain lazily loaded.
    _wirdWords ??= _loadWirdWords().catchError((Object error) {
      _wirdWords = null;
      throw error;
    });
    final future = _wirdWords!;
    final target = await Navigator.of(context)
        .push<({int page, AyahRange range})>(
          MaterialPageRoute(
            builder: (context) => Theme(
              data: _theme,
              child: FutureBuilder<QuranWords>(
                future: future,
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    final quran = snapshot.data!;
                    return WirdScreen(
                      repository: repository,
                      quran: quran,
                      onOpen: (portion) {
                        final pages = quran.pages(portion);
                        Navigator.pop(context, (
                          page: pages.first,
                          range: AyahRange(
                            firstPage: pages.first,
                            lastPage: pages.last,
                            start: portion.start,
                            end: portion.end,
                          ),
                        ));
                      },
                    );
                  }
                  return Scaffold(
                    appBar: AppBar(title: const Text('الورد')),
                    body: Center(
                      child: snapshot.hasError
                          ? const Text('تعذر تحميل الورد، أعد فتح الصفحة')
                          : const CircularProgressIndicator(),
                    ),
                  );
                },
              ),
            ),
          ),
        );
    if (target == null || !mounted) return;
    await _goTo(pageTarget(target.page), range: target.range);
  }

  Future<void> _openQuickJump() async {
    final index = widget.index;
    if (index == null) return;
    final target = await showQuickJump(
      context,
      index,
      _shownPage.value,
      theme: _theme,
    );
    _goTo(target);
  }

  void _setDarkMode(bool dark) {
    setState(() => _darkMode = dark);
    unawaited(_setBars());
    _settingWrites = _settingWrites.then((_) async {
      try {
        await widget.settings?.saveDarkMode(dark);
      } catch (_) {
        _showSaveFailure('الوضع الليلي', retry: () => _setDarkMode(_darkMode));
      }
    });
  }

  void _showSaveFailure(String what, {VoidCallback? retry}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(_readerMessage(Text('تعذر حفظ $what'), retry: retry));
  }

  static const _retryPadding = EdgeInsets.symmetric(horizontal: 8, vertical: 6);
  ({Object message, double height})? _visibleRetry;

  SnackBar _readerMessage(
    Widget content, {
    VoidCallback? retry,
    DismissDirection? dismissDirection,
  }) {
    final message = Object();
    return SnackBar(
      backgroundColor: _darkMode ? const Color(0xFF303030) : null,
      dismissDirection: dismissDirection,
      persist: retry != null,
      padding: retry == null ? null : _retryPadding,
      // Keep the action constrained to the space between the arrows, even
      // when large arrows or scaled text require it to wrap onto another line.
      content: retry == null
          ? content
          : _RetryMessageBody(
              onHeight: (height) {
                if (!mounted) return;
                if (height == 0) {
                  if (identical(_visibleRetry?.message, message)) {
                    setState(() => _visibleRetry = null);
                  }
                } else if (_visibleRetry !=
                    (message: message, height: height)) {
                  setState(
                    () => _visibleRetry = (message: message, height: height),
                  );
                }
              },
              child: OverflowBar(
                alignment: MainAxisAlignment.spaceBetween,
                overflowAlignment: OverflowBarAlignment.end,
                children: [
                  content,
                  SnackBarAction(label: 'إعادة المحاولة', onPressed: retry),
                ],
              ),
            ),
    );
  }

  Future<void> _saveBlackWhite(bool on) async {
    try {
      await widget.settings?.saveBlackWhite(on);
    } catch (_) {
      _showSaveFailure('إعداد الأبيض والأسود');
    }
  }

  Future<void> _saveArrowsShown(bool shown) async {
    try {
      await widget.settings?.saveArrowsShown(shown);
    } catch (_) {
      _showSaveFailure('إعداد الأسهم');
    }
  }

  Future<void> _saveArrowSize(double size) async {
    try {
      await widget.settings?.saveArrowSize(size);
    } catch (_) {
      _showSaveFailure('حجم الأسهم');
    }
  }

  Future<void> _savePageEdges(bool on) async {
    try {
      await widget.settings?.savePageEdges(on);
    } catch (_) {
      _showSaveFailure('إعداد أول وآخر كلمة');
    }
  }

  Future<void> _saveArrowSpot(String key) async {
    try {
      await widget.settings?.saveArrowSpot(key, _arrowSpots[key]!);
    } catch (_) {
      _showSaveFailure(
        'موضع السهم',
        retry: () => unawaited(_saveArrowSpot(key)),
      );
    }
  }

  late ToolbarPrefs _toolbar;
  bool _stripOpen = false;
  Offset? _ballDrag;
  static const _ballSize = 48.0;

  Future<void> _saveToolbar(ToolbarPrefs prefs) async {
    setState(() => _toolbar = prefs);
    try {
      await widget.toolbarSettings?.saveToolbar(prefs);
    } catch (_) {
      _showSaveFailure(
        'شريط الأدوات',
        retry: () => unawaited(_saveToolbar(_toolbar)),
      );
    }
  }

  void _wheelTurn(PointerSignalEvent event) {
    if (event is! PointerScrollEvent ||
        event.scrollDelta.dy.abs() <= event.scrollDelta.dx.abs()) {
      return;
    }
    if (_dragging) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (event) {
      final dy = (event as PointerScrollEvent).scrollDelta.dy;
      final burst = _wheelBurst?.isActive ?? false;
      _wheelBurst?.cancel();
      _wheelBurst = Timer(const Duration(milliseconds: 200), () {});
      if (!burst) _turn(dy > 0 ? 1 : -1);
    });
  }

  KeyEventResult _keyTurn(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (_dragging) return KeyEventResult.ignored;
    final delta = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowLeft => 1,
      LogicalKeyboardKey.arrowRight => -1,
      _ => 0,
    };
    if (delta == 0) return KeyEventResult.ignored;
    if (!_stripOpen) _turn(delta);
    return KeyEventResult.handled;
  }

  void _cancelReaderJump({bool cancelPrefetch = false}) {
    final controller = _controller;
    if (controller is LoadedPageController) {
      controller.cancelPendingNavigation();
    }
    if (cancelPrefetch || _requestedJump != null || _arrowTarget != null) {
      widget.bundle?.cancelPendingLoads();
    }
    _requestedJump = null;
    _pageSlider.currentState?.clearPendingJump();
  }

  void _turn(int delta) {
    final controller = _controller;
    if (!controller.hasClients) return;
    final base =
        _arrowTarget ??
        (controller.page ?? controller.initialPage.toDouble()).round();
    final target = base + delta;
    if (target < 0 || target >= _groupCount) return;
    _cancelReaderJump();
    _arrowTarget = target;
    final turn = ++_arrowTurns;
    controller.jumpToPage(target);
    unawaited(
      (controller is LoadedPageController
              ? controller.pending
              : Future<void>.value())
          .whenComplete(() {
            if (turn == _arrowTurns) _arrowTarget = null;
          }),
    );
  }

  Future<void> _readInsets() async {
    try {
      final data = await _platform.invokeMapMethod<String, dynamic>(
        'getInsets',
      );
      if (!mounted || data == null) return;
      double value(String key) => (data[key] as num?)?.toDouble() ?? 0;
      final cutout = EdgeInsets.fromLTRB(
        value('left'),
        value('top'),
        value('right'),
        value('bottom'),
      );
      final status = value('statusTop');
      if (cutout != _cutout || status != _statusTop) {
        _pageSlider.currentState?.cancelDrag();
        setState(() {
          _cutout = cutout;
          _statusTop = status;
        });
      }
    } on MissingPluginException {
      // Widget tests and non-Android hosts have no system bars to control.
    }
  }

  Future<void> _setBars() async {
    final generation = ++_barsApplyGeneration;
    bool current() =>
        mounted &&
        _lifecycle == AppLifecycleState.resumed &&
        generation == _barsApplyGeneration;
    if (!current()) return;
    final dark = _darkMode;
    final visible = _barsVisible;
    try {
      await _platform.invokeMethod<void>('setDarkMode', dark);
      if (!current()) return;
      await _platform.invokeMethod<void>('setBarsVisible', visible);
      if (!current()) return;
      await _readInsets();
    } on MissingPluginException {
      // Native Android owns the system bars.
    }
  }

  @override
  void didChangeMetrics() {
    _pageSlider.currentState?.cancelDrag();
    unawaited(_readInsets());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    setState(() => _lifecycle = state);
    if (state != AppLifecycleState.resumed) {
      _pageSlider.currentState?.cancelDrag();
    }
    _restartBarsCountdown();
    widget.sync?.foreground = state == AppLifecycleState.resumed;
    if (state != AppLifecycleState.resumed) return;
    unawaited(_setBars());
    unawaited(widget.mutashabihat?.check());
    if (widget.sync case final sync?) unawaited(sync.sync());
  }

  StreamSubscription<SyncChange>? _remoteChanges;

  void _showRemoteChange(SyncChange change) {
    if (!mounted) return;
    for (final key in change.words) {
      _pageInk[_wordPages[key]]?.changed();
    }
    if (change.words.isNotEmpty) _wordRevision.value++;
    if (change.bookmarks) {
      setState(() {
        _bookmarks
          ..clear()
          ..addAll(widget.navigation?.bookmarkSavedAt ?? const {});
      });
    }
  }

  void _toggleBars() {
    _changeBars(!_barsVisible);
  }

  void _saveLevel(int level, {required bool dark}) {
    _settingWrites = _settingWrites.then((_) async {
      try {
        if (dark) {
          await widget.settings?.saveDarkLevel(level);
        } else {
          await widget.settings?.saveGreyLevel(level);
        }
        if (mounted) {
          _settingFailures.value = {..._settingFailures.value}..remove(dark);
        }
      } catch (_) {
        if (!mounted) return;
        _settingFailures.value = {..._settingFailures.value, dark};
        if (_settingsOpen) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: _darkMode ? const Color(0xFF303030) : null,
            content: Text(
              "تعذر حفظ درجة ${dark ? 'النص الليلي' : 'النص الرمادي'}",
              style: _darkMode ? const TextStyle(color: Colors.white) : null,
            ),
            action: SnackBarAction(
              textColor: _darkMode ? Colors.white : null,
              label: 'إعادة المحاولة',
              onPressed: () =>
                  _saveLevel(dark ? _darkLevel : _greyLevel, dark: dark),
            ),
          ),
        );
      }
    });
  }

  Future<void> _openTutorials() async {
    var opened = false;
    try {
      opened = await (widget.websiteLauncher ?? defaultWebsiteLauncher)(
        Uri.parse('https://mushaf.ahmadjz.tech/tutorials'),
        LaunchMode.externalApplication,
      );
    } catch (_) {}
    if (!opened && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('تعذر فتح الشروحات')));
    }
  }

  Future<void> _openOtherVersion() async {
    var opened = false;
    try {
      opened = await (widget.websiteLauncher ?? defaultWebsiteLauncher)(
        Uri.parse(
          widget.web
              ? 'https://mushaf.ahmadjz.tech/app'
              : 'https://mushaf.ahmadjz.tech',
        ),
        LaunchMode.externalApplication,
      );
    } catch (_) {}
    if (!opened && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('تعذر فتح الرابط')));
    }
  }

  Future<void> _openFeedback() async {
    var opened = false;
    try {
      opened = await (widget.websiteLauncher ?? defaultWebsiteLauncher)(
        Uri.parse('https://t.me/thabit_mushaf?direct'),
        LaunchMode.externalApplication,
      );
    } catch (_) {}
    if (!opened && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('تعذر فتح الرابط')));
    }
  }

  bool _confirmingClear = false;
  bool _clearing = false;
  int _markEpoch = 0;

  String _clearLabel(List<int>? pages) => pages == null
      ? 'مسح تعليمات القرآن كله'
      : pages.length == 1
      ? 'مسح تعليمات الصفحة ${arabicDigits(pages.single)}'
      : 'مسح تعليمات الصفحتين ${arabicDigits(pages.first)} و${arabicDigits(pages.last)}';

  Future<void> _confirmClear(List<int>? pages) async {
    if (_confirmingClear) return;
    _confirmingClear = true;
    final scope = pages == null ? null : List<int>.of(pages);
    try {
      final snapshot = await showDialog<ClearMarksSnapshot>(
        context: context,
        builder: (context) => Theme(
          data: _theme,
          child: AlertDialog(
            title: Text(_clearLabel(scope)),
            content: const Text(
              'ستُمسح الكلمات الظاهرة والخطوط والأشكال. لا يمكن التراجع عن المسح.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إلغاء'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(
                  context,
                  widget.store.captureMarks(
                    pending: _pending.map(
                      (action) => action is WordAction
                          ? action.uuid
                          : (action as MarkAction).uuid,
                    ),
                  ),
                ),
                child: const Text('مسح'),
              ),
            ],
          ),
        ),
      );
      if (snapshot == null || !mounted) return;
      _clearing = true;
      _wordRevision.value++;
      if (_saveFailed) {
        _clearSaveBlocked.value = true;
        _showPendingSaveFailure();
        return;
      }
      await _savePending();
      if (!mounted) return;
      if (_saveFailed) {
        _clearSaveBlocked.value = true;
        _showPendingSaveFailure();
        return;
      }
      Set<String>? keys;
      if (scope != null) {
        final words = await _loadWirdWords();
        keys = {
          for (final word in words.words)
            if (scope.contains(word.page)) wordKey(word.location),
        };
      }
      if (!mounted) return;
      await widget.store.clearMarks(keys, snapshot: snapshot);
      _markEpoch++;
      if (!mounted) return;
      for (final ink in _pageInk.values) {
        ink.changed();
      }
      _wordRevision.value++;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('تعذر مسح التعليمات')));
      }
    } finally {
      _clearing = false;
      _confirmingClear = false;
      if (mounted) _wordRevision.value++;
    }
  }

  Future<String?>? _buildVersion;
  Future<String?> _readBuildVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return '${info.version}+${info.buildNumber}';
    } catch (_) {
      return null;
    }
  }

  Future<void> _openSettings({VoidCallback? onChanged}) async {
    _buildVersion ??= _readBuildVersion();
    _settingsOpen = true;
    late final MaterialPageRoute<void> route;
    await Navigator.of(context).push<void>(
      route = MaterialPageRoute<void>(
        builder: (context) => StatefulBuilder(
          builder: (context, updateSettings) {
            void updateSheet(VoidCallback change) {
              updateSettings(change);
              onChanged?.call();
            }

            final sample = widget.pages.firstWhere(
              (page) => page['lines'] != null,
            );
            final line = (sample['lines'] as List).firstWhere(
              (line) => (line['words'] as List).isNotEmpty,
            );
            final word = (line['words'] as List).first;
            return Theme(
              data: _theme,
              child: Scaffold(
                appBar: AppBar(title: const Text('الإعدادات')),
                backgroundColor: _background,
                body: SafeArea(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SwitchListTile(
                            title: const Text('الوضع الليلي'),
                            value: _darkMode,
                            onChanged: (value) {
                              _setDarkMode(value);
                              updateSheet(() {});
                            },
                          ),
                          SwitchListTile(
                            title: const Text('أسهم تقليب الصفحات'),
                            value: _arrowsShown,
                            onChanged: (value) {
                              setState(() => _arrowsShown = value);
                              updateSheet(() {});
                              unawaited(_saveArrowsShown(value));
                            },
                          ),
                          ListTile(
                            title: const Text('حجم أسهم التقليب'),
                            trailing: SizedBox.square(
                              dimension: maxArrowSize,
                              child: Center(
                                child: KeyedSubtree(
                                  key: const ValueKey('arrow-size-sample'),
                                  child: _arrowFace('next'),
                                ),
                              ),
                            ),
                          ),
                          Slider(
                            key: const ValueKey('arrow-size-slider'),
                            min: minArrowSize,
                            max: maxArrowSize,
                            divisions: (maxArrowSize - minArrowSize).round(),
                            value: _arrowSize,
                            semanticFormatterCallback: (value) =>
                                'حجم الأسهم ${value.round()}',
                            onChanged: (value) {
                              setState(() => _savedArrowSize = value);
                              updateSheet(() {});
                            },
                            onChangeEnd: (value) =>
                                unawaited(_saveArrowSize(value)),
                          ),
                          SwitchListTile(
                            title: const Text('أبيض وأسود'),
                            value: _blackWhite,
                            onChanged: (value) {
                              setState(() => _blackWhite = value);
                              updateSheet(() {});
                              unawaited(_saveBlackWhite(value));
                            },
                          ),
                          SwitchListTile(
                            title: const Text('إظهار أول وآخر كلمة في الصفحة'),
                            value: _pageEdges,
                            onChanged: (value) {
                              setState(() => _pageEdges = value);
                              updateSheet(() {});
                              unawaited(_savePageEdges(value));
                            },
                          ),
                          if (widget.sync case final sync?)
                            SyncSettings(engine: sync, theme: _theme),
                          Text(
                            _darkMode
                                ? 'سطوع النص في الوضع الليلي'
                                : 'درجة وضوح النص الرمادي',
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (final color in [_dim, _foreground])
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: FlatInk(
                                    color: color,
                                    background: _background,
                                    child: Text(
                                      word['text'] as String,
                                      style: wordStyle(
                                        sample['page'] as int,
                                        36,
                                      ),
                                      textScaler: TextScaler.noScaling,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          Slider(
                            key: const ValueKey('visibility-slider'),
                            min: 0,
                            max: 255,
                            divisions: 255,
                            // Keep stored RGB levels: old preferences retain their exact grey.
                            value: (_darkMode ? _darkLevel : 255 - _greyLevel)
                                .toDouble(),
                            semanticFormatterCallback: (value) =>
                                'الوضوح ${(value / 255 * 100).round()} بالمئة',
                            onChanged: (value) {
                              setState(() {
                                if (_darkMode) {
                                  _darkLevel = value.round();
                                } else {
                                  _greyLevel = 255 - value.round();
                                }
                              });
                              updateSheet(() {});
                            },
                            onChangeEnd: (value) => _saveLevel(
                              _darkMode ? value.round() : 255 - value.round(),
                              dark: _darkMode,
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('مخفي'),
                              const Text('واضح تمامًا'),
                            ],
                          ),
                          ValueListenableBuilder<Set<bool>>(
                            valueListenable: _settingFailures,
                            builder: (context, failures, child) => Column(
                              children: [
                                for (final dark in failures)
                                  Semantics(
                                    liveRegion: true,
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            "تعذر حفظ درجة ${dark ? 'النص الليلي' : 'النص الرمادي'}",
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () => _saveLevel(
                                            dark ? _darkLevel : _greyLevel,
                                            dark: dark,
                                          ),
                                          child: const Text('إعادة المحاولة'),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          ListTile(
                            title: const Text('مسح تعليمات القرآن كله'),
                            onTap: () => unawaited(_confirmClear(null)),
                          ),
                          SettingsAbout(
                            launcher:
                                widget.websiteLauncher ??
                                defaultWebsiteLauncher,
                          ),
                          ListTile(
                            title: const Text('شروحات'),
                            onTap: () => unawaited(_openTutorials()),
                          ),
                          ListTile(
                            title: Text(
                              widget.web
                                  ? 'تحميل تطبيق أندرويد'
                                  : 'النسخة على المتصفح',
                            ),
                            onTap: () => unawaited(_openOtherVersion()),
                          ),
                          FutureBuilder<String?>(
                            future: _buildVersion,
                            builder: (context, version) => Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              textDirection: TextDirection.rtl,
                              children: [
                                const Text('الإصدار'),
                                const SizedBox(width: 4),
                                Text(
                                  version.data ?? 'غير متاح',
                                  key: const ValueKey('app-version'),
                                  textDirection: TextDirection.ltr,
                                ),
                              ],
                            ),
                          ),
                          ListTile(
                            title: const Text('اقتراحات وملاحظات'),
                            onTap: () => unawaited(_openFeedback()),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    _settingsOpen = false;
    await route.completed;
    if (!mounted) return;
    for (final ink in _pageInk.values) {
      ink.changed();
    }
  }

  final _wordKeys = <int, String>{};
  final _pending = Queue<Object>();
  final _wordRevision = ValueNotifier<int>(0);
  Future<void>? _saveTask;
  bool _saveFailed = false;
  final _saveFailure = ValueNotifier<bool>(false);
  final _clearSaveBlocked = ValueNotifier<bool>(false);

  void _enqueue(Object action) {
    if (_clearing) return;
    assert(action is WordAction || action is MarkAction);
    _pending.add(action);
    _wordRevision.value++;
    if (!_saveFailed) unawaited(_savePending());
  }

  ({bool black, WordMarks marks}) _projected(String key) {
    var black = widget.store.state(key).black;
    var marks = widget.store.marks(key);
    for (final action in _pending) {
      if (action is WordAction && action.key == key) black = action.black;
      if (action is MarkAction && action.key == key) {
        marks = marks.withMark(action.kind, action.mark);
      }
    }
    return (black: black, marks: marks);
  }

  bool _hasPending(String key) => _pending.any(
    (action) =>
        (action is WordAction ? action.key : (action as MarkAction).key) == key,
  );

  Future<void> _savePending() =>
      _saveTask ??= _drainPending().whenComplete(() => _saveTask = null);

  Future<void> _drainPending() async {
    _saveFailed = false;
    _saveFailure.value = false;
    _clearSaveBlocked.value = false;
    try {
      while (_pending.isNotEmpty) {
        final next = _pending.first;
        if (next is WordAction) {
          await widget.store.save(next);
        } else {
          await widget.store.saveMark(next as MarkAction);
        }
        _pending.removeFirst();
        final key = next is WordAction ? next.key : (next as MarkAction).key;
        if (mounted) _pageInk[_wordPages[key]]?.changed();
        if (mounted) _wordRevision.value++;
      }
      if (mounted) _closeSaveMessage();
    } catch (_) {
      _saveFailed = true;
      if (mounted) {
        _saveFailure.value = true;
        _showPendingSaveFailure();
      }
    }
  }

  void _showPendingSaveFailure() {
    if (_saveMessage == null) {
      final message = _saveMessage = ScaffoldMessenger.of(context).showSnackBar(
        _readerMessage(
          ValueListenableBuilder<bool>(
            valueListenable: _clearSaveBlocked,
            builder: (context, stopped, _) => Text(
              stopped
                  ? 'تعذر الحفظ، لم تُمسح التعليمات. أعد المحاولة بعد حفظ التغييرات.'
                  : 'تعذر الحفظ',
              style: _darkMode ? const TextStyle(color: Colors.white) : null,
            ),
          ),
          dismissDirection: DismissDirection.none,
          retry: () {
            _saveMessage = null;
            unawaited(_savePending());
          },
        ),
      );
      unawaited(
        message.closed.then((_) {
          if (identical(_saveMessage, message)) _saveMessage = null;
        }),
      );
    }
  }

  void _closeSaveMessage() {
    if (_saveMessage == null) return;
    _saveMessage = null;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }

  final _pageInk = <int, PageInkController>{};
  final _wordPages = <String, int>{};
  final _bundleRevision = ValueNotifier<int>(0);
  final _viewport = GlobalKey();
  final _metrics = <int, ({double width, double left, double right})>{};
  final _headings = <String, HeadingInk>{};
  double _widest = 1;
  double _edgeInk = 0;
  double _tallest = 1;
  double _size = 1;

  @override
  void initState() {
    super.initState();
    _lifecycle =
        WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed;
    _darkMode = widget.settings?.darkMode ?? false;
    _greyLevel = widget.settings?.greyLevel ?? 176;
    _darkLevel = widget.settings?.darkLevel ?? 80;
    _arrowsShown = widget.settings?.arrowsShown ?? true;
    _blackWhite = widget.settings?.blackWhite ?? widget.eInk;
    _arrowSpots = {...?widget.settings?.arrowSpots};
    _savedArrowSize = widget.settings?.arrowSize;
    _pageEdges = widget.settings?.pageEdges ?? false;
    final last = widget.navigation?.lastPage;
    _selected = math.max(0, widget.pages.indexWhere((p) => p['page'] == last));
    _savedLastPage = last;
    _toolbar = widget.toolbarSettings?.toolbar ?? const ToolbarPrefs();
    WidgetsBinding.instance.addObserver(this);
    _remoteChanges = widget.sync?.local.remoteChanges.listen(_showRemoteChange);
    unawaited(_setBars());
    _measureBundle();
  }

  @override
  void didUpdateWidget(covariant Reader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.pages, widget.pages)) _measureBundle();
  }

  MushafBundle? _measuredBundle;

  void _measureBundle() {
    final reuse =
        widget.bundle != null && identical(_measuredBundle, widget.bundle);
    _measuredBundle = widget.bundle;
    final previousMetrics = Map.of(_metrics);
    final previousHeadings = Map.of(_headings);
    if (!reuse) {
      previousMetrics.clear();
      for (final ink in previousHeadings.values) {
        ink.dispose();
      }
      previousHeadings.clear();
    }
    _headings.clear();
    _metrics.clear();
    _widest = widget.bundle?.metrics.widest ?? 1;
    _edgeInk = widget.bundle?.metrics.edgeInk ?? 0;
    _tallest = widget.bundle?.metrics.tallest ?? 1;
    _wordKeys.clear();
    _wordPages.clear();
    for (final page in widget.pages) {
      if (page['lines'] == null) continue;
      _tallest = math.max(_tallest, inkHeight(page));
      for (final line in page['lines'] as List) {
        final words = line['words'] as List;
        if (line['heading'] != null) {
          final band = '${page['page']}-${line['number']}';
          _headings[band] =
              previousHeadings.remove(band) ??
              HeadingInk(
                line['heading'] as Map<String, dynamic>,
                opening: (page['page'] as int) <= 2,
              );
        }
        if (words.isEmpty) continue;
        var width = (words.length - 1) * .09;
        for (final word in words) {
          final cached = previousMetrics[word['id']];
          final prepared = widget.bundle == null
              ? null
              : word['metrics'] as List;
          if (cached == null && prepared == null) widget.onMeasureWord?.call();
          final metric =
              cached ??
              (prepared == null
                  ? measureWord(word as Map<String, dynamic>, page)
                  : (
                      width: (prepared[0] as num).toDouble(),
                      left: (prepared[1] as num).toDouble(),
                      right: (prepared[2] as num).toDouble(),
                    ));
          _metrics[word['id'] as int] = metric;
          _wordKeys[word['id'] as int] = wordKey(word['location'] as String);
          _wordPages[wordKey(word['location'] as String)] = page['page'] as int;
          width += metric.width;
        }
        _widest = math.max(_widest, width);
        // RTL starts at the right. Advance boxes exclude glyph overhangs;
        // preserve room at both outer ink edges when width limits the page.
        final first = _metrics[words.first['id']]!;
        final last = _metrics[words.last['id']]!;
        if (line['centered'] != true) {
          _edgeInk = math.max(
            _edgeInk,
            (first.right - first.width - last.left) / 2,
          );
        }
      }
    }
    for (final ink in previousHeadings.values) {
      ink.dispose();
    }
    final retained = {
      for (final p in widget.pages)
        if (p['lines'] != null) p['page'],
    };
    _pageInk.removeWhere((number, ink) {
      if (retained.contains(number) || ink.owner != null) return false;
      ink.dispose();
      return true;
    });
  }

  void _showLoadError(VoidCallback retry) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      _readerMessage(
        Text(
          'تعذر تحميل الصفحة',
          style: _darkMode ? const TextStyle(color: Colors.white) : null,
        ),
        retry: retry,
      ),
    );
  }

  Future<void> _prefetch(int number) async {
    try {
      final loaded = await widget.bundle!.loadNear(
        number,
        extraPages: _flaggedPages == null
            ? const []
            : _neighbourPages(_groups, _groupOf(number)),
      );
      if (mounted && loaded) {
        _measureBundle();
        _bundleRevision.value++;
        if (!_scrolling) _prewarm();
      }
    } catch (_) {
      _showLoadError(
        () => unawaited(_prefetch(widget.pages[_selected]['page'] as int)),
      );
    }
  }

  bool _dragging = false;
  bool? _spread;
  final _selectedIndex = ValueNotifier(0);
  int get _selected => _selectedIndex.value;
  set _selected(int index) => _selectedIndex.value = index;
  int? _pendingPrefetch;
  int _warmGeneration = 0;
  Timer? _warmTimer;
  TextStyle? _baseTextStyle;
  double? _wordSize;
  PageController _controller = PageController();

  @override
  void dispose() {
    _barsHideTimer?.cancel();
    _wheelBurst?.cancel();
    unawaited(_remoteChanges?.cancel());
    _warmTimer?.cancel();
    widget.bundle?.cancelPendingLoads();
    WidgetsBinding.instance.removeObserver(this);
    _settingFailures.dispose();
    _shownPage.dispose();
    _selectedIndex.dispose();
    unawaited(widget.mutashabihat?.close());
    _highlight.dispose();
    _rangeHighlight.dispose();
    _saveFailure.dispose();
    _clearSaveBlocked.dispose();
    _bundleRevision.dispose();
    _wordRevision.dispose();
    for (final ink in _pageInk.values) {
      ink.dispose();
    }
    for (final ink in _headings.values) {
      ink.dispose();
    }
    _controller.dispose();
    super.dispose();
  }

  int? _wordAt(Offset point, {bool shortTap = false}) {
    final viewport = _viewport.currentContext?.findRenderObject() as RenderBox?;
    if (viewport == null || !viewport.hasSize) return null;
    final visible = viewport.localToGlobal(Offset.zero) & viewport.size;
    if (!visible.contains(point)) return null;
    int? nearestWord;
    var bestOutside = double.infinity;
    var bestEdge = double.infinity;
    for (final ink in _pageInk.values) {
      if (ink.owner == null || !ink.owner!.attached || !ink.owner!.hasSize) {
        continue;
      }
      if (!ink.globalRect(Offset.zero & ink.owner!.size).overlaps(visible)) {
        continue;
      }
      final hit = ink.hitAt(point, shortTap: shortTap);
      if (hit != null &&
          (hit.outside < bestOutside ||
              (hit.outside == bestOutside && hit.edge < bestEdge))) {
        bestOutside = hit.outside;
        bestEdge = hit.edge;
        nearestWord = hit.id;
      }
    }
    return nearestWord;
  }

  Future<void> _openMutashabihat(String key) async {
    final repository = widget.mutashabihat;
    if (repository == null || widget.index == null) return;
    final target = await Navigator.of(context).push<NavTarget>(
      MaterialPageRoute(
        builder: (_) => Theme(
          data: _theme,
          child: MutashabihatScreen(
            data: repository.data,
            texts: repository.texts,
            index: widget.index!,
            location: key.substring('qul-v4-hafs:'.length),
            blackWhite: _blackWhite,
          ),
        ),
      ),
    );
    if (!mounted) return;
    _end();
    await _goTo(target);
  }

  void _start(LongPressStartDetails details) {
    if (_clearing) return;
    setState(() => _dragging = true);
    final id = _wordAt(details.globalPosition);
    if (id == null) return;
    final key = _wordKeys[id]!;
    final now = _projected(key);
    var applied = false;
    for (final tool in _toolbar.tools) {
      final style = tool.style;
      if (style == null) {
        if (!now.black && !_pinned(key)) {
          applied = true;
          _enqueue(WordAction(key, true));
        }
      } else if (now.marks.of(style.kind)?.style != style) {
        applied = true;
        _enqueue(
          MarkAction(key, style.kind, (style: style, color: _toolbar.color)),
        );
      }
    }
    if (!applied &&
        ((widget.store.state(key).black && now.black) || _pinned(key))) {
      unawaited(_openMutashabihat(key));
    }
  }

  bool _tapWord(int id) {
    if (_clearing) return true;
    final key = _wordKeys[id]!;
    final shown = (
      black: widget.store.state(key).black,
      marks: widget.store.marks(key),
    );
    if (!shown.marks.isEmpty) {
      unawaited(_openMarkBox(key, shown));
      return true;
    } else if (shown.black && _projected(key).black && !_pinned(key)) {
      _enqueue(WordAction(key, false));
      return true;
    }
    return false;
  }

  Future<void> _openMarkBox(
    String key,
    ({bool black, WordMarks marks}) original,
  ) async {
    final rows =
        <
          ({
            String label,
            Color? swatch,
            bool Function(({bool black, WordMarks marks}) word) on,
            Object Function(bool on) act,
          })
        >[
          if (original.black && !_pinned(key))
            (
              label: 'ظاهر',
              swatch: null,
              on: (word) => word.black,
              act: (on) => WordAction(key, on),
            ),
          for (final kind in MarkKind.values)
            if (original.marks.of(kind) case final mark?)
              (
                label: _styleLabels[mark.style]!,
                swatch: _markInk(mark.color),
                on: (word) => word.marks.of(kind) != null,
                act: (on) => MarkAction(key, kind, on ? mark : null),
              ),
        ];
    final epoch = _markEpoch;
    var closing = false;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Theme(
        data: _theme,
        child: ValueListenableBuilder<int>(
          valueListenable: _wordRevision,
          builder: (dialogContext, _, _) {
            final intended = _projected(key);
            if (!closing &&
                !rows.any((row) => row.on(intended)) &&
                !_hasPending(key)) {
              closing = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (dialogContext.mounted &&
                    ModalRoute.of(dialogContext)?.isCurrent == true) {
                  Navigator.of(dialogContext).pop();
                }
              });
            }
            return AlertDialog(
              key: const ValueKey('mark-box'),
              contentPadding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ValueListenableBuilder<bool>(
                    valueListenable: _saveFailure,
                    builder: (context, failed, _) => failed
                        ? Row(
                            key: const ValueKey('mark-box-failure'),
                            children: [
                              const SizedBox(width: 16),
                              const Expanded(child: Text("تعذر الحفظ")),
                              TextButton(
                                onPressed: () => unawaited(_savePending()),
                                child: const Text('إعادة المحاولة'),
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                  for (final row in rows)
                    CheckboxListTile(
                      key: ValueKey('mark-row-${row.label}'),
                      dense: true,
                      value: row.on(intended),
                      title: Text(row.label),
                      secondary: row.swatch == null
                          ? null
                          : CircleAvatar(
                              radius: 8,
                              backgroundColor: row.swatch,
                            ),
                      onChanged: _clearing || epoch != _markEpoch
                          ? null
                          : (on) {
                              if (_clearing || epoch != _markEpoch) {
                                return;
                              }
                              if (on == null || on == row.on(_projected(key))) {
                                return;
                              }
                              _enqueue(row.act(on));
                            },
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    if (_clearing || epoch != _markEpoch) {
                      return;
                    }
                    final now = _projected(key);
                    if (now.black && !_pinned(key)) {
                      _enqueue(WordAction(key, false));
                    }
                    for (final kind in MarkKind.values) {
                      if (now.marks.of(kind) != null) {
                        _enqueue(MarkAction(key, kind, null));
                      }
                    }
                    closing = true;
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text('مسح الكل'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  static const _styleLabels = {
    MarkStyle.singleLine: 'خط واحد',
    MarkStyle.doubleLine: 'خطان',
    MarkStyle.rectangle: 'مستطيل',
    MarkStyle.circle: 'دائرة',
  };

  void _end() {
    if (!_dragging) return;
    setState(() => _dragging = false);
  }

  bool get _scrolling =>
      _controller.hasClients && _controller.position.isScrollingNotifier.value;

  bool get _onPage {
    final page = _controller.hasClients ? _controller.page : null;
    return page == null || (page - page.round()).abs() < 1e-3;
  }

  void _afterScroll() {
    if (!_onPage) return;
    if (widget.pages.isNotEmpty) {
      _saveLastPage(widget.pages[_selected]['page'] as int);
    }
    final pending = _pendingPrefetch;
    _pendingPrefetch = null;
    if (pending != null && widget.bundle != null) {
      unawaited(_prefetch(pending));
    }
    _prewarm();
  }

  void _prewarm() {
    final base = _baseTextStyle, size = _wordSize;
    if (!mounted || base == null || size == null || widget.pages.isEmpty) {
      return;
    }
    final generation = ++_warmGeneration;
    final current = widget.pages[_selected]['page'] as int;
    final odd = current.isOdd ? current : current - 1;
    final wanted = _spread == true
        ? [odd - 2, odd - 1, odd + 2, odd + 3]
        : [current - 1, current + 1];
    final work = <({List words, TextStyle style})>[
      for (final page in widget.pages)
        if (wanted.contains(page['page']) && page['lines'] != null)
          for (final line in page['lines'] as List)
            if (line['type'] == 'ayah')
              (
                words: line['words'] as List,
                style: base.merge(wordStyle(page['page'] as int, size)),
              ),
    ];
    var next = 0;
    void step() {
      if (generation != _warmGeneration || !mounted || _scrolling || !_onPage) {
        return;
      }
      if (next == work.length) return;
      final scheduler = SchedulerBinding.instance;
      if (scheduler.transientCallbackCount > 0) {
        scheduler.addPostFrameCallback((_) => step());
        return;
      }
      final line = work[next++];
      for (final word in line.words) {
        final metric = _metrics[word['id']];
        if (metric == null) continue;
        paragraphPool.prewarm(
          word['text'] as String,
          line.style,
          metric.width * size,
        );
      }
      _warmTimer = Timer(Duration.zero, step);
    }

    _warmTimer?.cancel();
    _warmTimer = Timer(Duration.zero, step);
  }

  @override
  Widget build(BuildContext context) {
    final spread =
        MediaQuery.sizeOf(context).width > MediaQuery.sizeOf(context).height;
    final groups = _pageGroups(spread, flagged: _flaggedPages);
    if (_flaggedPages != null &&
        !groups.any(
          (g) => g.any((p) => p['page'] == widget.pages[_selected]['page']),
        )) {
      final number = widget.pages[_selected]['page'] as int;
      final partner = number.isOdd ? number + 1 : number - 1;
      _selected = widget.pages.indexWhere((p) => p['page'] == partner);
    }
    if (_spread != spread) {
      _cancelReaderJump(cancelPrefetch: true);
      final selectedPage = widget.pages.isEmpty
          ? 1
          : widget.pages[_selected]['page'];
      final index = groups.indexWhere(
        (g) => g.any((p) => p['page'] == selectedPage),
      );
      final flagged = _flaggedPages;
      final old = _controller;
      _controller = widget.bundle == null
          ? PageController(initialPage: math.max(0, index))
          : LoadedPageController(
              initialPage: math.max(0, index),
              onLoadError: (index, error) {
                final group = groups[index];
                final request = _requestedJump;
                _requestedJump = null;
                // Both orientations contain the flagged page, while a
                // landscape partner may disappear on rotation to portrait.
                final fallback = group.firstWhere(
                  (page) => flagged == null || flagged.contains(page['page']),
                );
                final exact =
                    request != null &&
                    group.any((page) => page['page'] == request.target.page);
                final target = exact
                    ? request.target
                    : pageTarget(fallback['page'] as int);
                _showLoadError(() {
                  if (flagged != null && identical(flagged, _flaggedPages)) {
                    _cancelReaderJump();
                    _controller.jumpToPage(_groupOf(target.page));
                  } else {
                    unawaited(
                      _goTo(target, range: exact ? request.range : null),
                    );
                  }
                });
              },
              prepare: (index) async {
                final bundle = widget.bundle!;
                final first = groups[index].first['page'] as int;
                final shown = [for (final p in groups[index]) p['page'] as int];
                if (shown.every((n) => bundle.pages[n - 1]['lines'] != null)) {
                  return;
                }
                final loaded = await bundle.loadNear(
                  first,
                  extraPages: _flaggedPages == null
                      ? const []
                      : _neighbourPages(groups, index),
                );
                if (mounted && loaded) {
                  _measureBundle();
                  _bundleRevision.value++;
                }
              },
            );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        old.dispose();
        if (mounted && index >= 0) {
          _shownPage.value = groups[index].first['page'] as int;
        }
        if (mounted && widget.bundle != null) {
          // Rotation invalidates navigation and prefetch alike. Restore the
          // visible window even when no page-change callback follows.
          unawaited(_prefetch(widget.pages[_selected]['page'] as int));
        }
      });
      _spread = spread;
      _arrowTarget = null;
    }
    _groupCount = groups.length;
    _groups = groups;
    final screen = MediaQuery.sizeOf(context);
    final flaggedTop = _barsVisible
        ? math.max(_statusTop, _cutout.top) + 56
        : _cutout.top;
    return Theme(
      data: _theme,
      child: Focus(
        autofocus: true,
        onKeyEvent: _keyTurn,
        child: Scaffold(
          backgroundColor: _background,
          resizeToAvoidBottomInset: false,
          body: Stack(
            fit: StackFit.expand,
            children: [
              Padding(
                padding: _flaggedPages == null
                    ? _cutout
                    : _cutout.copyWith(top: flaggedTop + 32),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final pageWidth = constraints.maxWidth / (spread ? 2 : 1);
                    final pageHeight =
                        constraints.maxHeight - 4 - _headerHeight;
                    final side = spread
                        ? 7.0
                        : MediaQuery.sizeOf(context).width * .02;
                    _contentWidth = pageWidth - side * 2;
                    // Reserve number clearance only when the last line's spare ink
                    // space cannot contain it. This bound keeps one font size throughout.
                    final text = _textSize(
                      _contentWidth,
                      (pageHeight - 14) / 15,
                    );
                    final base = DefaultTextStyle.of(context).style;
                    final restyled =
                        base != _baseTextStyle || text.size != _wordSize;
                    _baseTextStyle = base;
                    _wordSize = text.size;
                    if (restyled) {
                      WidgetsBinding.instance.addPostFrameCallback(
                        (_) => _prewarm(),
                      );
                    }
                    return GestureDetector(
                      key: _viewport,
                      behavior: HitTestBehavior.opaque,
                      onLongPressStart: _start,
                      onLongPressEnd: (_) => _end(),
                      onLongPressCancel: _end,
                      onTapUp: (details) {
                        _highlight.value = null;
                        _rangeHighlight.value = null;
                        final id = _wordAt(
                          details.globalPosition,
                          shortTap: true,
                        );
                        if (id == null || !_tapWord(id)) _toggleBars();
                      },
                      child: Listener(
                        onPointerDown: _readerPointerDown,
                        onPointerUp: _readerPointerEnd,
                        onPointerCancel: _readerPointerEnd,
                        child: NotificationListener<ScrollNotification>(
                          onNotification: (notification) {
                            if (notification.depth != 0) return false;
                            if (notification is ScrollStartNotification) {
                              _warmGeneration++;
                              if (notification.dragDetails != null) {
                                _cancelReaderJump();
                                _arrowTarget = null;
                                _arrowTurns++;
                              }
                            } else if (notification is ScrollEndNotification) {
                              _afterScroll();
                            }
                            return false;
                          },
                          child: Directionality(
                            // Keep physical swipes unchanged under the Arabic app locale.
                            textDirection: TextDirection.ltr,
                            child: PageView.builder(
                              key: ValueKey((spread, _pagingRevision)),
                              controller: _controller,
                              reverse: true,
                              physics: _dragging
                                  ? const NeverScrollableScrollPhysics()
                                  : widget.bundle == null
                                  ? const PageScrollPhysics()
                                  : LoadedPagePhysics(
                                      first: () => groups.indexWhere(
                                        (g) => g.every(
                                          (p) =>
                                              widget.bundle!.pages[(p['page']
                                                      as int) -
                                                  1]['lines'] !=
                                              null,
                                        ),
                                      ),
                                      last: () => groups.lastIndexWhere(
                                        (g) => g.every(
                                          (p) =>
                                              widget.bundle!.pages[(p['page']
                                                      as int) -
                                                  1]['lines'] !=
                                              null,
                                        ),
                                      ),
                                    ),
                              itemCount: groups.length,
                              onPageChanged: (index) {
                                debugPrint(
                                  'READER_PAGE ${groups[index].first['page']}',
                                );
                                final controller = _controller;
                                if (controller is LoadedPageController) {
                                  controller.cancelPendingNavigation();
                                }
                                final requested = _requestedJump;
                                _requestedJump = null;
                                final keep =
                                    requested?.target.page ??
                                    widget.pages[_selected]['page'];
                                final kept =
                                    groups[index].any((p) => p['page'] == keep)
                                    ? widget.pages.indexWhere(
                                        (p) => p['page'] == keep,
                                      )
                                    : -1;
                                _selected = kept >= 0
                                    ? kept
                                    : widget.pages.indexWhere(
                                        (p) =>
                                            p['page'] ==
                                            groups[index].first['page'],
                                      );
                                final range = requested?.range;
                                if (kept >= 0 && range != null) {
                                  _rangeHighlight.value = range;
                                }
                                final highlight = _highlight.value;
                                if (highlight != null &&
                                    !groups[index].any(
                                      (p) => p['page'] == highlight.page,
                                    )) {
                                  _highlight.value = null;
                                }
                                _shownPage.value =
                                    groups[index].first['page'] as int;
                                _pendingPrefetch =
                                    groups[index].first['page'] as int;
                                if (!_scrolling) _afterScroll();
                              },
                              itemBuilder: (context, index) => Listener(
                                onPointerSignal: _wheelTurn,
                                child: Row(
                                  textDirection: TextDirection.rtl,
                                  children: [
                                    for (final page in groups[index])
                                      Expanded(
                                        child: _LoadedReaderPage(
                                          revision: _bundleRevision,
                                          page: () => widget.pages.firstWhere(
                                            (p) => p['page'] == page['page'],
                                          ),
                                          buildPage: (page) => _page(
                                            page,
                                            text.size,
                                            text.width,
                                            pageHeight,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (_barsVisible && widget.pages.isNotEmpty)
                _bottomPageSlider(screen, flaggedTop),
              if (_arrowsShown) ...[
                _arrow('next', screen, spread),
                _arrow('previous', screen, spread),
              ],
              if (_barsVisible) _topBar(),
              if (_flaggedPages != null)
                Positioned(
                  top: flaggedTop,
                  left: _cutout.left + 4,
                  child: Material(
                    color: _background,
                    child: SizedBox(
                      height: 32,
                      child: TextButton.icon(
                        key: const ValueKey('exit-flagged'),
                        style: TextButton.styleFrom(
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        onPressed: () => _goTo(pageTarget(_normalPage!)),
                        icon: const Icon(Icons.close, size: 16),
                        label: const Text(
                          'صفحات الكلمات المعلّمة',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  ),
                ),
              if (_stripOpen)
                Positioned.fill(
                  child: GestureDetector(
                    key: const ValueKey('toolbar-barrier'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _setStripOpen(false),
                  ),
                ),
              if (!_toolbar.hidden) ..._ball(screen),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bottomPageSlider(Size screen, double headerBottom) {
    final media = MediaQuery.of(context);
    final padding = media.viewPadding;
    final gestures = media.systemGestureInsets;
    final safeBottom = math.max(
      _cutout.bottom,
      math.max(padding.bottom, gestures.bottom),
    );
    final arrowClearance = _arrowsShown
        ? _cutout.bottom + _arrowInset + _arrowSize
        : 0.0;
    final retry = _visibleRetry;
    final retryClearance = retry == null
        ? 0.0
        : _cutout.bottom +
              padding.bottom +
              _retryPadding.vertical +
              retry.height;
    final top = math.max(
      headerBottom + (_flaggedPages == null ? 0 : 32),
      math.max(_cutout.top, math.max(padding.top, gestures.top)),
    );
    final maxBottom = math.max(0.0, screen.height - top - PageSlider.height);
    // At compact heights the Retry message can occupy the entire slider space.
    if (retry != null && 8 + retryClearance > maxBottom) {
      return const SizedBox.shrink();
    }
    return Positioned(
      left: math.max(_cutout.left, math.max(padding.left, gestures.left)),
      right: math.max(_cutout.right, math.max(padding.right, gestures.right)),
      bottom: math.min(
        8 + math.max(safeBottom, math.max(arrowClearance, retryClearance)),
        maxBottom,
      ),
      height: PageSlider.height,
      child: ValueListenableBuilder<int>(
        valueListenable: _selectedIndex,
        builder: (context, _, _) => PageSlider(
          key: _pageSlider,
          selectedPage: () => widget.pages[_selected]['page'] as int,
          index: widget.index,
          foreground: _foreground,
          surface: _barSurface,
          enabled: _barsCanHide,
          onPointerHeld: _holdReaderPointer,
          onPointerReleased: _releaseReaderPointer,
          onUse: _restartBarsCountdown,
          onJump: (page) async {
            if (_barsCanHide) await _goTo(pageTarget(page), fromSlider: true);
          },
        ),
      ),
    );
  }

  Widget _topBar() => Positioned(
    key: const ValueKey('top-bar'),
    top: 0,
    left: 0,
    right: 0,
    child: Listener(
      onPointerDown: _barPointerDown,
      onPointerUp: _readerPointerEnd,
      onPointerCancel: _readerPointerEnd,
      child: Material(
        color: _barSurface,
        elevation: 1,
        child: Padding(
          padding: EdgeInsets.only(
            top: math.max(_statusTop, _cutout.top),
            left: _cutout.left + 4,
            right: _cutout.right + 16,
          ),
          child: SizedBox(
            height: 56,
            child: Row(
              textDirection: TextDirection.rtl,
              children: [
                PopupMenuButton<String>(
                  tooltip: 'القائمة',
                  icon: const Icon(Icons.more_vert),
                  onSelected: (item) {
                    _restartBarsCountdown();
                    if (item == 'clear') {
                      unawaited(_confirmClear(_shownPages));
                    } else if (item == 'flagged') {
                      unawaited(_openFlagged());
                    } else if (item == 'wird') {
                      unawaited(_openWird());
                    } else if (item == 'jump') {
                      unawaited(_openQuickJump());
                    } else if (item == 'toolbar') {
                      unawaited(_saveToolbar(_toolbar.copyWith(hidden: false)));
                    } else {
                      unawaited(_openSettings());
                    }
                  },
                  itemBuilder: (context) => [
                    if (_flaggedPages == null)
                      readerMenuItem(ReaderMenuAction.flagged),
                    PopupMenuItem(
                      value: 'clear',
                      child: Text(_clearLabel(_shownPages)),
                    ),
                    if (widget.wird != null ||
                        widget.store is SqliteRevealStore)
                      readerMenuItem(ReaderMenuAction.wird),
                    if (widget.index != null)
                      readerMenuItem(ReaderMenuAction.jump),
                    if (_toolbar.hidden)
                      const PopupMenuItem(
                        value: 'toolbar',
                        child: Text('إظهار شريط الأدوات'),
                      ),
                    readerMenuItem(ReaderMenuAction.settings),
                  ],
                ),
                if (widget.index != null)
                  IconButton(
                    tooltip: 'قائمة السور',
                    icon: const Icon(
                      Icons.arrow_forward,
                      textDirection: TextDirection.ltr,
                    ),
                    onPressed: () {
                      _restartBarsCountdown();
                      unawaited(_openNavigation());
                    },
                  ),
                Expanded(
                  child: ValueListenableBuilder<int>(
                    valueListenable: _shownPage,
                    builder: (context, number, _) {
                      final place = pagePlace(
                        widget.pages.firstWhere(
                          (page) => page['page'] == number,
                        ),
                      );
                      return Column(
                        textDirection: TextDirection.rtl,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (place != null)
                            Text(
                              surahNames[place.surah - 1],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textDirection: TextDirection.rtl,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          Text(
                            place == null
                                ? 'صفحة $number'
                                : 'صفحة $number، جزء ${place.juz}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textDirection: TextDirection.rtl,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                if (widget.index != null)
                  IconButton(
                    tooltip: 'بحث',
                    icon: const Icon(Icons.search),
                    onPressed: () {
                      _restartBarsCountdown();
                      unawaited(_openSearch());
                    },
                  ),
                if (widget.navigation != null)
                  ValueListenableBuilder<int>(
                    valueListenable: _shownPage,
                    builder: (context, _, _) {
                      final saved = _shownPages.any(_bookmarks.containsKey);
                      return IconButton(
                        key: const ValueKey('bookmark-button'),
                        tooltip: saved
                            ? 'إزالة العلامة'
                            : 'وضع علامة على الصفحة',
                        icon: Icon(
                          saved ? Icons.bookmark : Icons.bookmark_border,
                        ),
                        onPressed: _bookmarkSaving
                            ? null
                            : () {
                                _restartBarsCountdown();
                                unawaited(_toggleBookmark());
                              },
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  static const _toolIcons = {
    MarkTool.visible: Icons.visibility,
    MarkTool.singleLine: Icons.format_underlined,
    MarkTool.doubleLine: Icons.format_underlined,
    MarkTool.rectangle: Icons.crop_square,
    MarkTool.circle: Icons.circle_outlined,
  };
  static const _toolLabels = {
    MarkTool.visible: 'ظاهر',
    MarkTool.singleLine: 'خط واحد',
    MarkTool.doubleLine: 'خطان',
    MarkTool.rectangle: 'مستطيل',
    MarkTool.circle: 'دائرة',
  };

  Widget _toolIcon(MarkTool tool, Color color) {
    final icon = Icon(_toolIcons[tool], color: color);
    if (tool != MarkTool.doubleLine) return icon;
    return Stack(
      alignment: Alignment.center,
      children: [
        icon,
        Positioned(
          bottom: 0,
          child: Container(width: 14, height: 2, color: color),
        ),
      ],
    );
  }

  List<Widget> _ball(Size screen) {
    const half = _ballSize / 2;
    final left = _cutout.left, right = screen.width - _cutout.right;
    final top = _cutout.top + half,
        bottom = screen.height - _cutout.bottom - half;
    Offset clamp(Offset point) => Offset(
      point.dx.clamp(left, math.max(left, right)),
      point.dy.clamp(top, math.max(top, bottom)),
    );
    final spot = _toolbar.spot;
    final center = clamp(
      _ballDrag ??
          (spot == null
              ? Offset(right, screen.height / 2)
              : Offset(spot.dx * screen.width, spot.dy * screen.height)),
    );
    final colour = _markInk(_toolbar.color);
    final shown = _toolbar.tools.lastOrNull;
    void drop() {
      final at = _ballDrag;
      if (at == null) return;
      var x = clamp(at).dx;
      if (x - left < _ballSize) x = left;
      if (right - x < _ballSize) x = right;
      final y = clamp(at).dy;
      _ballDrag = null;
      unawaited(
        _saveToolbar(
          _toolbar.copyWith(spot: Offset(x / screen.width, y / screen.height)),
        ),
      );
    }

    return [
      Positioned(
        left: center.dx - half,
        top: center.dy - half,
        child: GestureDetector(
          key: const ValueKey('toolbar-ball'),
          behavior: HitTestBehavior.opaque,
          dragStartBehavior: DragStartBehavior.down,
          onTap: () => _setStripOpen(!_stripOpen),
          onPanStart: (_) {
            if (!_toolbar.pinned) setState(() => _ballDrag = center);
          },
          onPanUpdate: (details) {
            final at = _ballDrag;
            if (at != null) setState(() => _ballDrag = at + details.delta);
          },
          onPanEnd: (_) => drop(),
          onPanCancel: drop,
          child: Semantics(
            button: true,
            label: 'شريط الأدوات',
            value: [for (final tool in _toolbar.tools) _toolLabels[tool]]
                .join(', '),
            child: Container(
              width: _ballSize,
              height: _ballSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _foreground.withValues(alpha: .08),
                border: Border.all(color: colour.withValues(alpha: .5)),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (shown == null)
                    Icon(Icons.block, color: _foreground.withValues(alpha: .35))
                  else
                    _toolIcon(shown, colour),
                  if (_toolbar.tools.length > 1)
                    Positioned(
                      right: 6,
                      top: 4,
                      child: Text(
                        '${_toolbar.tools.length}',
                        style: TextStyle(fontSize: 10, color: colour),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
      if (_stripOpen) _strip(screen, center),
    ];
  }

  Widget _strip(Size screen, Offset ball) {
    const width = 300.0;
    final below = ball.dy < screen.height / 2;
    final left = (ball.dx - width / 2)
        .clamp(8.0, math.max(8.0, screen.width - width - 8))
        .toDouble();
    Widget toggle({
      required String key,
      required String tooltip,
      required bool on,
      required Widget icon,
      required VoidCallback onPressed,
    }) => IconButton(
      key: ValueKey(key),
      tooltip: tooltip,
      isSelected: on,
      style: IconButton.styleFrom(
        backgroundColor: on ? _foreground.withValues(alpha: .12) : null,
      ),
      onPressed: onPressed,
      icon: icon,
    );
    return Positioned(
      left: left,
      top: below ? ball.dy + _ballSize / 2 + 8 : null,
      bottom: below ? null : screen.height - ball.dy + _ballSize / 2 + 8,
      width: width,
      child: Material(
        key: const ValueKey('toolbar-strip'),
        color: _darkMode ? const Color(0xFF181818) : Colors.white,
        elevation: 4,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final tool in MarkTool.values)
                    toggle(
                      key: 'tool-${tool.name}',
                      tooltip: _toolLabels[tool]!,
                      on: _toolbar.tools.contains(tool),
                      icon: _toolIcon(
                        tool,
                        _toolbar.tools.contains(tool)
                            ? _markInk(_toolbar.color)
                            : _foreground.withValues(alpha: .5),
                      ),
                      onPressed: () =>
                          unawaited(_saveToolbar(_toolbar.toggle(tool))),
                    ),
                ],
              ),
              if (!_blackWhite)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (final colour in MarkColor.values)
                      InkResponse(
                        key: ValueKey('colour-${colour.name}'),
                        onTap: () => unawaited(
                          _saveToolbar(_toolbar.copyWith(color: colour)),
                        ),
                        child: Semantics(
                          selected: _toolbar.color == colour,
                          label: colour.arabicLabel,
                          child: Container(
                            width: 28,
                            height: 28,
                            margin: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colour.paint(_foreground),
                              border: _toolbar.color == colour
                                  ? Border.all(
                                      color: _foreground.withValues(alpha: .6),
                                      width: 3,
                                    )
                                  : Border.all(
                                      color: _foreground.withValues(alpha: .15),
                                    ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  toggle(
                    key: 'toolbar-top-bar',
                    tooltip: _barsVisible
                        ? 'إخفاء الشريط العلوي'
                        : 'إظهار الشريط العلوي',
                    on: _barsVisible,
                    icon: const Icon(Icons.vertical_align_top),
                    onPressed: _toggleBars,
                  ),
                  toggle(
                    key: 'toolbar-pin',
                    tooltip: _toolbar.pinned
                        ? 'إلغاء تثبيت شريط الأدوات'
                        : 'تثبيت شريط الأدوات',
                    on: _toolbar.pinned,
                    icon: const Icon(Icons.push_pin_outlined),
                    onPressed: () => unawaited(
                      _saveToolbar(_toolbar.copyWith(pinned: !_toolbar.pinned)),
                    ),
                  ),
                  toggle(
                    key: 'toolbar-hide',
                    tooltip: 'إخفاء شريط الأدوات',
                    on: false,
                    icon: const Icon(Icons.visibility_off_outlined),
                    onPressed: () {
                      _setStripOpen(false);
                      unawaited(_saveToolbar(_toolbar.copyWith(hidden: true)));
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _arrow(String name, Size screen, bool spread) {
    final key = '${spread ? 'landscape' : 'portrait'}-$name';
    final half = _arrowSize / 2;
    final safe = Rect.fromLTRB(
      _cutout.left + half,
      _cutout.top + half,
      screen.width - _cutout.right - half,
      screen.height - _cutout.bottom - half,
    );
    final spot = _arrowSpots[key];
    final corner = safe.deflate(_arrowInset);
    final wanted = spot == null
        ? Offset(name == 'next' ? corner.left : corner.right, corner.bottom)
        : Offset(spot.dx * screen.width, spot.dy * screen.height);
    final center = Offset(
      wanted.dx.clamp(safe.left, math.max(safe.left, safe.right)),
      wanted.dy.clamp(safe.top, math.max(safe.top, safe.bottom)),
    );
    void moveTo(Offset target) => setState(
      () => _arrowSpots[key] = Offset(
        (target.dx.clamp(safe.left, math.max(safe.left, safe.right))) /
            screen.width,
        (target.dy.clamp(safe.top, math.max(safe.top, safe.bottom))) /
            screen.height,
      ),
    );
    return Positioned(
      left: center.dx - half,
      top: center.dy - half,
      child: GestureDetector(
        key: ValueKey('arrow-$name'),
        behavior: HitTestBehavior.opaque,
        onTap: () => _turn(name == 'next' ? 1 : -1),
        onLongPressStart: (_) => _arrowDragOrigins[name] = center,
        onLongPressMoveUpdate: (details) =>
            moveTo(_arrowDragOrigins[name]! + details.offsetFromOrigin),
        onLongPressEnd: (_) {
          _arrowDragOrigins.remove(name);
          if (_arrowSpots.containsKey(key)) unawaited(_saveArrowSpot(key));
        },
        child: Semantics(
          button: true,
          label: name == 'next' ? 'الصفحة التالية' : 'الصفحة السابقة',
          child: _arrowFace(name),
        ),
      ),
    );
  }

  Widget _arrowFace(String name) => Container(
    width: _arrowSize,
    height: _arrowSize,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: _foreground.withValues(alpha: .06),
    ),
    child: Icon(
      name == 'next' ? Icons.chevron_left : Icons.chevron_right,
      textDirection: TextDirection.ltr,
      size: _arrowSize * .56,
      color: _foreground.withValues(alpha: .35),
    ),
  );

  ({double size, double width}) _textSize(double width, double height) {
    _size = math.min(width / (_widest + 2 * _edgeInk), height / _tallest);
    return (size: _size, width: _size * _widest);
  }

  Widget _page(
    Map<String, dynamic> page,
    double fontSize,
    double textWidth,
    double pageHeight,
  ) {
    final number = page['page'] as int;
    if (page['lines'] == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final lines = page['lines'] as List;
    final spare = (pageHeight / 15 - inkHeight(page) * fontSize) / 2;
    final strip = number <= 2 ? 0.0 : math.max(0.0, (14 - spare) * 30 / 29);
    final slotHeight = (pageHeight - strip) / 15;
    final height = number <= 2 ? textWidth * 47 / 543 : slotHeight;
    final ink = _pageInk.putIfAbsent(
      number,
      () => PageInkController(widget.store),
    );
    ink.store = widget.store;
    ink.dim = _dim;
    ink.foreground = _foreground;
    ink.background = _background;
    ink.blackWhite = _blackWhite;
    ink.edges = _pageEdges
        ? _edgeKeys.putIfAbsent(number, () => pageEdgeKeys(page))
        : const {};
    final place = pagePlace(page);
    final chrome = _darkMode ? const Color(0xFFB0B0B0) : Colors.black;
    final spread = _spread == true;
    final painted = PaintedInkPage(
      controller: ink,
      child: SizedBox(
        key: ValueKey('page-$number'),
        child: Stack(
          children: [
            Positioned.fill(
              child: PageBorder(
                key: ValueKey('page-border-$number'),
                right: number.isOdd,
                left: number.isEven || spread,
                color: chrome,
                thinnest: _blackWhite ? 1 : .6,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 2, 2, 2),
              child: Column(
                children: [
                  Center(
                    child: SizedBox(
                      key: ValueKey('page-header-$number'),
                      width: textWidth,
                      height: _headerHeight,
                      child: RepaintBoundary(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: chrome,
                                  width: _blackWhite ? 1 : .5,
                                ),
                              ),
                            ),
                            child: Row(
                              textDirection: TextDirection.rtl,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                if (place != null)
                                  for (final label in [
                                    'الجزء ${arabicDigits(place.juz)}',
                                    surahNames[place.surah - 1],
                                  ])
                                    Flexible(
                                      child: Text(
                                        label,
                                        textDirection: TextDirection.rtl,
                                        textScaler: TextScaler.noScaling,
                                        softWrap: false,
                                        overflow: TextOverflow.clip,
                                        style: _chromeTextStyle.copyWith(
                                          fontSize: 10,
                                          height: 1.2,
                                          color: chrome,
                                        ),
                                      ),
                                    ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: pageHeight,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          bottom: strip,
                          child: number <= 2
                              ? Center(
                                  child: SizedBox(
                                    height: textWidth * 892 / 543,
                                    child: Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        for (final line in lines)
                                          Positioned(
                                            left: 0,
                                            right: 0,
                                            // Source coordinates relative to the normal
                                            // 543 x 892 ink block beginning at y=157.
                                            top:
                                                textWidth *
                                                (line['type'] == 'surah_name'
                                                    ? 142
                                                    : 278.5 +
                                                          ((line['number']
                                                                      as int) -
                                                                  2) *
                                                              47) /
                                                543,
                                            child: _line(
                                              page,
                                              line as Map<String, dynamic>,
                                              fontSize,
                                              textWidth,
                                              height,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                )
                              : Column(
                                  children: [
                                    for (final line in lines)
                                      _line(
                                        page,
                                        line as Map<String, dynamic>,
                                        fontSize,
                                        textWidth,
                                        height,
                                      ),
                                  ],
                                ),
                        ),
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: IgnorePointer(
                            child: RepaintBoundary(
                              child: SizedBox(
                                height: 12,
                                child: Center(
                                  child: Text(
                                    arabicDigits(number),
                                    key: ValueKey('page-number-$number'),
                                    textScaler: TextScaler.noScaling,
                                    style: _chromeTextStyle.copyWith(
                                      fontSize: 10,
                                      height: 1.2,
                                      color: chrome,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              key: ValueKey('ayah-shade-$number'),
              painter: AyahShadePainter(
                ink: ink,
                page: number,
                highlight: _highlight,
                range: _rangeHighlight,
                dark: _darkMode,
                blackWhite: _blackWhite,
              ),
            ),
          ),
        ),
        painted,
      ],
    );
  }

  Widget _line(
    Map<String, dynamic> page,
    Map<String, dynamic> line,
    double size,
    double textWidth,
    double height,
  ) {
    final number = page['page'] as int;
    final words = line['words'] as List;
    final band = '$number-${line['number']}';
    Widget content;
    if (line['type'] != 'ayah') {
      // Reference ink boxes at the same scale as the 543 px normal text
      // block: pages 1/2/50, rendered from the owner's 1441 .ai originals.
      final kind = (line['heading'] as Map<String, dynamic>)['kind'];
      final dimensions = kind == 'compact'
          ? const Size(172, 40)
          : kind == 'wide'
          ? const Size(307, 40)
          : number == 1
          ? const Size(101, 29)
          : number == 2
          ? const Size(93, 31)
          : Size(133 * _headings[band]!.bounds.width / 295.9669529186764, 45);
      content = Center(
        child: SizedBox(
          key: ValueKey('heading-$band'),
          width: textWidth * dimensions.width / 543,
          height: textWidth * dimensions.height / 543,
          child: FlatInk(
            color: _foreground,
            background: _background,
            child: CustomPaint(painter: _headings[band]),
          ),
        ),
      );
      if (number > 2) {
        content = Transform.translate(
          offset: Offset(0, textWidth * 29.5 / 543 - height / 2),
          child: content,
        );
      }
      if (kind == 'wide') {
        // Preserve the printed heading-to-basmallah distance even when the
        // full-screen line bands are taller than the natural text scale.
        content = Transform.translate(
          offset: Offset(0, textWidth * 63.5 / 543 - height),
          child: content,
        );
      }
    } else {
      final font = page['font'] as Map<String, dynamic>;
      content = PaintedWordLine(
        controller: _pageInk[number]!,
        words: words,
        metrics: _metrics,
        fontSize: size,
        height: height,
        inkHeight: inkHeight(page) * size,
        baseline:
            (height - inkHeight(page) * size) / 2 +
            size * (font['yMax'] as num) / (font['unitsPerEm'] as num),
        centered: line['centered'] == true,
        style: wordStyle(number, size),
      );
    }
    if (words.isNotEmpty && line['centered'] != true) {
      final first = _metrics[words.first['id']]!;
      final last = _metrics[words.last['id']]!;
      // Only correct ink that would cross this page's physical edge. In
      // height-limited views the existing spare margin already contains it.
      final spare = math.max(0.0, (_contentWidth - textWidth) / 2);
      final right = (first.right - first.width) * size;
      final left = last.left * size;
      final shift = right > spare
          ? spare - right
          : left < -spare
          ? -spare - left
          : 0.0;
      content = Transform.translate(offset: Offset(shift, 0), child: content);
    }
    return SizedBox(
      key: ValueKey('line-$number-${line['number']}'),
      height: height,
      width: double.infinity,
      // Keep the complete hit band while scaling justified lines with the font.
      // A height-limited spread must not stretch its inter-word gaps sideways.
      child: SizedBox(
        child: Center(
          child: SizedBox(width: textWidth, child: content),
        ),
      ),
    );
  }
}

// Bundle arrivals rebuild only slots whose parsed page object changed.
class _ReaderJump {
  const _ReaderJump(this.target, this.range);

  final NavTarget target;
  final AyahRange? range;
}

class _RetryMessageBody extends StatefulWidget {
  const _RetryMessageBody({required this.onHeight, required this.child});

  final ValueChanged<double> onHeight;
  final Widget child;

  @override
  State<_RetryMessageBody> createState() => _RetryMessageBodyState();
}

class _RetryMessageBodyState extends State<_RetryMessageBody> {
  void _reportHeight() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onHeight(context.size!.height);
    });
  }

  @override
  void initState() {
    super.initState();
    _reportHeight();
  }

  @override
  void dispose() {
    final onHeight = widget.onHeight;
    WidgetsBinding.instance.addPostFrameCallback((_) => onHeight(0));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<SizeChangedLayoutNotification>(
        onNotification: (_) {
          _reportHeight();
          return true;
        },
        child: SizeChangedLayoutNotifier(child: widget.child),
      );
}

class _LoadedReaderPage extends StatefulWidget {
  const _LoadedReaderPage({
    required this.revision,
    required this.page,
    required this.buildPage,
  });
  final ValueNotifier<int> revision;
  final Map<String, dynamic> Function() page;
  final Widget Function(Map<String, dynamic>) buildPage;
  @override
  State<_LoadedReaderPage> createState() => _LoadedReaderPageState();
}

class _LoadedReaderPageState extends State<_LoadedReaderPage> {
  late Map<String, dynamic> page;
  late Widget content;
  void refresh() {
    final next = widget.page();
    if (!identical(next, page)) {
      setState(() {
        page = next;
        content = widget.buildPage(page);
      });
    }
  }

  @override
  void initState() {
    super.initState();
    page = widget.page();
    content = widget.buildPage(page);
    widget.revision.addListener(refresh);
  }

  @override
  void didUpdateWidget(covariant _LoadedReaderPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.revision != widget.revision) {
      oldWidget.revision.removeListener(refresh);
      widget.revision.addListener(refresh);
    }
    page = widget.page();
    content = widget.buildPage(page);
  }

  @override
  void dispose() {
    widget.revision.removeListener(refresh);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => content;
}

class PageBorder extends StatelessWidget {
  const PageBorder({
    super.key,
    required this.left,
    required this.right,
    required this.color,
    this.thinnest = .6,
  });
  final bool left;
  final bool right;
  final Color color;
  final double thinnest;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(
      painter: _PageBorderPainter(left, right, color, thinnest),
    ),
  );
}

class _PageBorderPainter extends CustomPainter {
  _PageBorderPainter(this.left, this.right, this.color, this.thinnest);
  final bool left;
  final bool right;
  final Color color;
  final double thinnest;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = Paint()
      ..color = color
      ..strokeWidth = 1.2;
    final inner = Paint()
      ..color = color
      ..strokeWidth = thinnest;
    for (final (show, outerX, innerX) in [
      (right, size.width - 2, size.width - 4.5),
      (left, 2.0, 4.5),
    ]) {
      if (!show) continue;
      canvas.drawLine(
        Offset(outerX, 2),
        Offset(outerX, size.height - 2),
        outer,
      );
      canvas.drawLine(
        Offset(innerX, 3),
        Offset(innerX, size.height - 3),
        inner,
      );
    }
  }

  @override
  bool shouldRepaint(_PageBorderPainter old) =>
      old.left != left ||
      old.right != right ||
      old.color != color ||
      old.thinnest != thinnest;
}

class AyahShadePainter extends CustomPainter {
  AyahShadePainter({
    required this.ink,
    required this.page,
    required this.highlight,
    required this.dark,
    this.blackWhite = false,
    this.range,
  }) : super(repaint: Listenable.merge([ink, highlight, ?range]));
  final bool blackWhite;
  final PageInkController ink;
  final int page;
  final ValueNotifier<({int page, int surah, int ayah})?> highlight;
  final bool dark;
  final ValueNotifier<AyahRange?>? range;

  static const _lightShade = Color(0xFFD3E6F2);
  static const _darkShade = Color(0xFF1F3A48);
  static const _lightGreyShade = Color(0xFFDDDDDD);
  static const _darkGreyShade = Color(0xFF383838);
  Color get shade => switch ((dark, blackWhite)) {
    (false, false) => _lightShade,
    (true, false) => _darkShade,
    (false, true) => _lightGreyShade,
    (true, true) => _darkGreyShade,
  };

  List<Rect> runs() {
    final target = highlight.value;
    final bounds = range?.value;
    if (bounds == null && (target == null || target.page != page)) {
      return const [];
    }
    final prefix = target == null ? '' : '${target.surah}:${target.ayah}:';
    final lines = <double, Rect>{};
    for (final word in ink.words) {
      if (bounds != null
          ? !bounds.contains(page, word.location)
          : !word.location.startsWith(prefix)) {
        continue;
      }
      final rect = Rect.fromLTRB(
        word.box.left,
        word.band.top,
        word.box.right,
        word.band.bottom,
      );
      lines.update(
        word.band.top,
        (run) => run.expandToInclude(rect),
        ifAbsent: () => rect,
      );
    }
    return lines.values.toList();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = shade;
    for (final run in runs()) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(run.left - 3, run.top, run.right + 3, run.bottom),
          const Radius.circular(4),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(AyahShadePainter old) =>
      old.ink != ink ||
      old.page != page ||
      old.dark != dark ||
      old.blackWhite != blackWhite ||
      old.range != range;
}

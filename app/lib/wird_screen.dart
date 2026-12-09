import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';

import 'mushaf_index.dart';
import 'quran_index.dart';
import 'reveal_store.dart';
import 'sync_local.dart';
import 'wird_planner.dart';

abstract class WirdRepository {
  Stream<SyncChange> get remoteChanges;
  Future<List<Map<String, Object?>>> read(SyncKind kind);
  Future<void> save(
    SyncKind kind,
    String name,
    Map<String, Object?> data, {
    String? date,
  });
}

class StoredWird implements WirdRepository {
  StoredWird(this.store);
  final SqliteRevealStore store;
  @override
  Stream<SyncChange> get remoteChanges => store.remoteChanges;
  @override
  Future<List<Map<String, Object?>>> read(SyncKind kind) =>
      store.wirdValues(kind);
  @override
  Future<void> save(
    SyncKind kind,
    String name,
    Map<String, Object?> data, {
    String? date,
  }) => store.saveWird(kind, name, data, date: date);
}

class WirdScreen extends StatefulWidget {
  const WirdScreen({
    super.key,
    required this.repository,
    required this.quran,
    required this.onOpen,
    this.now = DateTime.now,
  });
  final WirdRepository repository;
  final QuranWords quran;
  final void Function(Portion) onOpen;
  final DateTime Function() now;
  @override
  State<WirdScreen> createState() => _WirdScreenState();
}

class _WirdScreenState extends State<WirdScreen> with WidgetsBindingObserver {
  StreamSubscription<SyncChange>? _changes;
  Timer? _midnight;
  ReviewPlan? _review, _quick;
  HifzPlan? _hifz;
  int _hifzDays = 5;
  List<DayLog> _logs = [];
  bool _loading = true, _busy = false, _extra = false;
  String? _error;
  int _revision = 0;
  int? _reviewPosition, _quickPosition;
  List<int> _quickTarget = [];
  List<int> _reviewTarget = [], _recentTarget = [], _promotedPages = [];
  Portion? _todayPortion, _nextPortion;
  bool _canExtend = false;
  final _portionLabels = <String, String>{};
  WirdStats? _stats;
  List<ReviewWeek> _weeks = [];
  String? _loadedDate;
  String get _date => _loadedDate ?? localDate(widget.now());
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _changes = widget.repository.remoteChanges.listen((change) {
      if (change.planner) unawaited(_load());
    });
    _scheduleMidnight();
    unawaited(_load());
  }

  void _scheduleMidnight() {
    _midnight?.cancel();
    final now = widget.now();
    _midnight = Timer(
      DateTime(now.year, now.month, now.day + 1).difference(now),
      () {
        if (mounted) {
          _extra = false;
          unawaited(_load());
          _scheduleMidnight();
        }
      },
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _extra = false;
      unawaited(_load());
      _scheduleMidnight();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _changes?.cancel();
    _midnight?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final revision = ++_revision;
    final now = widget.now();
    final planner = WirdPlanner(widget.quran, now: () => now);
    final date = localDate(now);
    try {
      final plans = await widget.repository.read(SyncKind.plan);
      final rows = await widget.repository.read(SyncKind.dayLog);
      if (!mounted || revision != _revision) return;
      ReviewPlan? review, quick;
      HifzPlan? hifz;
      var hifzDays = 5;
      for (final row in plans) {
        final d = row['data'] as Map;
        if (d['removed'] == true) continue;
        final ranges = [
          for (final r in d['ranges'] as List)
            PageRange((r as List)[0] as int, r[1] as int),
        ];
        if (row['kind'] == 'review' || row['kind'] == 'quick') {
          final plan = ReviewPlan(
            ranges,
            d['amount'] as int,
            d['days'] as int,
            start: d['start'] as int?,
            startDate: d['startDate'] as String?,
            startAt: d['startAt'] as int?,
          );
          if (row['kind'] == 'quick') {
            quick = plan;
          } else {
            review = plan;
          }
        } else if (row['kind'] == 'hifz') {
          hifz = HifzPlan(
            ranges,
            HifzUnit.values.byName(d['unit'] as String),
            d['recent'] as int,
          );
          hifzDays = d['days'] as int? ?? 5;
        }
      }
      final logs = <DayLog>[];
      for (final row in rows) {
        final d = row['data'] as Map, date = row['date'] as String;
        switch (row['kind']) {
          case 'review':
            logs.add(
              DayLog.review(
                date,
                (d['pages'] as List).cast<int>(),
                at: d['at'] as int?,
              ),
            );
          case 'quick':
            logs.add(
              DayLog.quick(
                date,
                (d['pages'] as List).cast<int>(),
                at: d['at'] as int?,
              ),
            );
          case 'hifz':
            logs.add(
              DayLog.hifz(
                date,
                Portion(d['start'] as String, d['end'] as String),
              ),
            );
          case 'recent':
            logs.add(DayLog.recent(date, d['done'] as bool));
        }
      }
      final promoted = hifz == null ? <int>[] : planner.promoted(hifz, logs);
      final reviewTarget = review == null
          ? <int>[]
          : planner
                .review(
                  review,
                  logs
                      .where((l) => l.kind != 'review' || l.date != date)
                      .toList(),
                  promoted: promoted,
                )
                .pages;
      final reviewPosition = review == null
          ? null
          : planner.review(review, logs, promoted: promoted).pages.first;
      final todayPortion = hifz == null ? null : planner.todayHifz(hifz, logs);
      final nextPortion = hifz == null ? null : planner.nextHifz(hifz, logs);
      final canExtend =
          todayPortion != null &&
          planner.canExtendHifz(todayPortion, nextPortion);
      final recent = hifz == null ? <int>[] : planner.recent(hifz, logs);
      final stats = planner.stats(review, hifz, logs);
      final weeks = planner.weeklyReviewed(logs);
      final labels = <String, String>{};
      for (final p in [todayPortion, nextPortion]) {
        if (p != null) {
          labels['${p.start}-${p.end}'] =
              '${_ayahLabel(p.start)} – ${_ayahLabel(p.end)} · ${_pageLabel(widget.quran.pages(p))}';
        }
      }
      setState(() {
        _loadedDate = date;
        _quickTarget = quick == null
            ? []
            : planner
                  .quick(
                    quick,
                    logs
                        .where((l) => l.kind != 'quick' || l.date != date)
                        .toList(),
                  )
                  .pages;
        _quickPosition = quick == null
            ? null
            : planner.quick(quick, logs).pages.first;
        _quick = quick;
        _reviewTarget = reviewTarget;
        _reviewPosition = reviewPosition;
        _promotedPages = promoted;
        _todayPortion = todayPortion;
        _nextPortion = nextPortion;
        _canExtend = canExtend;
        if (!canExtend) _extra = false;
        _recentTarget = recent;
        _stats = stats;
        _weeks = weeks;
        _portionLabels
          ..clear()
          ..addAll(labels);
        _review = review;
        _hifz = hifz;
        _hifzDays = hifzDays;
        _logs = logs;
        _loading = false;
        _error = null;
      });
    } catch (_) {
      if (mounted && revision == _revision) {
        setState(() {
          _loading = false;
          _error = 'تعذر تحميل الورد';
        });
      }
    }
  }

  Future<bool> _write(Future<void> Function() work) async {
    if (_busy) return false;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await work();
      await _load();
      return _error == null;
    } catch (_) {
      if (mounted) setState(() => _error = 'تعذر الحفظ، حاول مجددًا');
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  DayLog? _today(String kind) {
    final rows = _logs.where((l) => l.kind == kind && l.date == _date);
    return rows.isEmpty ? null : rows.last;
  }

  Portion _pagesPortion(List<int> pages) {
    final words = widget.quran.words;
    return Portion(
      words.firstWhere((w) => w.page == pages.first).location,
      words.lastWhere((w) => w.page == pages.last).location,
    );
  }

  String _pageLabel(List<int> pages) {
    // Preserve gaps and wrap in the displayed references.
    final chunks = <String>[];
    for (var i = 0; i < pages.length;) {
      final first = pages[i];
      var last = first;
      i++;
      while (i < pages.length && pages[i] == last + 1) {
        last = pages[i++];
      }
      chunks.add(
        first == last
            ? arabicDigits(first)
            : '${arabicDigits(first)}–${arabicDigits(last)}',
      );
    }
    return 'صفحة ${chunks.join('، ')}';
  }

  Widget _references(List<int> pages, String key) {
    final pieces = <List<int>>[];
    for (final page in pages) {
      if (pieces.isEmpty || pieces.last.last + 1 != page) {
        pieces.add([page]);
      } else {
        pieces.last.add(page);
      }
    }
    return Wrap(
      children: [
        for (var i = 0; i < pieces.length; i++)
          TextButton(
            key: ValueKey('$key-$i'),
            onPressed: () => widget.onOpen(_pagesPortion(pieces[i])),
            child: Text(_pageLabel(pieces[i])),
          ),
      ],
    );
  }

  String _ayahLabel(String word) {
    final parts = word.split(':').map(int.parse).toList();
    return '${surahNames[parts[0] - 1]}:${arabicDigits(parts[1])}';
  }

  Widget _card(String title, List<Widget> children) => Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          ...children,
        ],
      ),
    ),
  );
  String _weekCount(String kind, int target) {
    final n = switch (kind) {
      'review' => _stats!.thisWeek,
      'quick' => _stats!.quickThisWeek,
      _ => _stats!.hifzThisWeek,
    };
    return 'هذا الأسبوع ${arabicDigits(n)}/${arabicDigits(target)}';
  }

  Widget _recordDay(
    DateTime opening,
    String selected,
    ValueChanged<String> change,
  ) {
    final today = localDate(opening);
    final yesterday = localDate(
      DateTime(opening.year, opening.month, opening.day - 1),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              key: const ValueKey('record-today'),
              label: const Text('اليوم'),
              selected: selected == today,
              onSelected: (_) => change(today),
            ),
            ChoiceChip(
              key: const ValueKey('record-yesterday'),
              label: const Text('أمس'),
              selected: selected == yesterday,
              onSelected: (_) => change(yesterday),
            ),
          ],
        ),
        Text(
          selected.replaceAllMapped(
            RegExp(r'\d'),
            (m) => arabicDigits(int.parse(m[0]!)),
          ),
        ),
      ],
    );
  }

  Future<String?> _confirmRecord(
    String title,
    DateTime opening, {
    String? Function(String)? validate,
  }) {
    var date = localDate(opening);
    return showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) {
          final error = validate?.call(date);
          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: Text(title),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _recordDay(
                    opening,
                    date,
                    (value) => update(() => date = value),
                  ),
                  if (error != null) Text(error),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('إلغاء'),
                ),
                TextButton(
                  onPressed: error != null
                      ? null
                      : () => Navigator.pop(context, date),
                  child: const Text('تسجيل'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _logHifz(Portion portion) async {
    final opening = widget.now();
    final planner = WirdPlanner(widget.quran, now: () => opening);
    String? validate(String date) {
      try {
        planner.hifzEntry(portion, _logs, date: date);
        return null;
      } on StateError catch (error) {
        return error.message;
      }
    }

    final date = await _confirmRecord(
      'تسجيل الحفظ',
      opening,
      validate: validate,
    );
    if (date == null || !mounted) return;
    await _write(() async {
      final next = planner.hifzEntry(portion, _logs, date: date).portion!;
      await widget.repository.save(SyncKind.dayLog, 'hifz', {
        'start': next.start,
        'end': next.end,
      }, date: date);
      _extra = false;
    });
  }

  Future<void> _logRecent(bool done) async {
    final date = await _confirmRecord('مراجعة المحفوظ الجديد', widget.now());
    if (date == null || !mounted) return;
    await _write(
      () => widget.repository.save(SyncKind.dayLog, 'recent', {
        'done': done,
      }, date: date),
    );
  }

  Future<void> _logReview(List<int> target, {String kind = 'review'}) async {
    final opening = widget.now();
    var date = localDate(opening);
    final plan = kind == 'quick' ? _quick! : _review!;
    final all = ({
      ...rangePages(plan.ranges),
      if (kind == 'review') ..._promotedPages,
    }).toList()..sort();
    List<int> selectedPages() {
      final logs = _logs.where((l) => l.kind == kind && l.date == date);
      return logs.isEmpty ? target : logs.last.pages;
    }

    final initial = selectedPages();
    var start = initial.first;
    var input = arabicDigits(initial.last);
    String? error;
    final pages = await showDialog<List<int>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('إلى أي صفحة قرأت؟'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _recordDay(opening, date, (value) {
                  if (value == date) return;
                  update(() {
                    date = value;
                    final pages = selectedPages();
                    start = pages.first;
                    input = arabicDigits(pages.last);
                    error = null;
                  });
                }),
                if (_logs.any((l) => l.kind == kind && l.date == date))
                  const Text('سيحل هذا التسجيل محل تسجيل هذا اليوم'),
                KeyedSubtree(
                  key: ValueKey(date),
                  child: TextFormField(
                    initialValue: input,
                    onChanged: (value) => input = value,
                    key: ValueKey('$kind-end'),
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'صفحة النهاية',
                      errorText: error,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إلغاء'),
              ),
              TextButton(
                onPressed: () {
                  final end = readNumber(input);
                  if (end == null || !all.contains(end)) {
                    update(
                      () => error = kind == 'quick'
                          ? 'اختر صفحة من نطاق النظرة السريعة'
                          : 'اختر صفحة من نطاق المراجعة',
                    );
                    return;
                  }
                  final from = all.indexOf(start), to = all.indexOf(end);
                  Navigator.pop(context, [
                    for (
                      var i = 0;
                      i <= (to - from + all.length) % all.length;
                      i++
                    )
                      all[(from + i) % all.length],
                  ]);
                },
                child: const Text('تسجيل'),
              ),
            ],
          ),
        ),
      ),
    );
    if (pages != null && mounted) {
      await _write(
        () => widget.repository.save(SyncKind.dayLog, kind, {
          'pages': pages,
          'at': widget.now().millisecondsSinceEpoch,
        }, date: date),
      );
    }
  }

  Widget _todayTab() {
    if (_review == null && _quick == null && _hifz == null) {
      return const Center(child: Text('أعدّ الخطة للبدء'));
    }
    final review = _reviewTarget;
    final completed = _today('hifz');
    final portion = _extra ? _nextPortion : _todayPortion;
    final recent = _recentTarget;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (_review != null)
          _card('مراجعة', [
            _references(_today('review')?.pages ?? review, 'review-reference'),
            Text(_weekCount('review', _review!.daysPerWeek)),
            if (_today('review') != null) const Text('تم التسجيل ✓'),
            TextButton(
              onPressed: _busy ? null : () => _logReview(review),
              child: const Text('تسجيل المراجعة'),
            ),
          ]),
        if (_quick != null)
          _card('نظرة سريعة', [
            _references(
              _today('quick')?.pages ?? _quickTarget,
              'quick-reference',
            ),
            Text(_weekCount('quick', _quick!.daysPerWeek)),
            if (_today('quick') != null) const Text('تم التسجيل ✓'),
            TextButton(
              onPressed: _busy
                  ? null
                  : () => _logReview(_quickTarget, kind: 'quick'),
              child: const Text('تسجيل النظرة السريعة'),
            ),
          ]),
        if (_hifz != null) ...[
          _card('حفظ جديد', [
            Text(_weekCount('hifz', _hifzDays)),
            if (portion == null)
              const Text('اكتملت الخطة')
            else ...[
              TextButton(
                key: const ValueKey('hifz-reference'),
                onPressed: () => widget.onOpen(portion),
                child: Text(_portionLabels['${portion.start}-${portion.end}']!),
              ),
              if (completed != null && !_extra) ...[
                const Text('تم الحفظ ✓'),
                if (_canExtend)
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() => _extra = true),
                    child: const Text('زيادة'),
                  ),
              ] else
                TextButton(
                  onPressed: _busy ? null : () => _logHifz(portion),
                  child: const Text('حفظته ✓'),
                ),
            ],
          ]),
          _card('مراجعة المحفوظ الجديد', [
            if (recent.isEmpty)
              const Text('لا شيء بعد')
            else ...[
              _references(recent, 'recent-reference'),
              CheckboxListTile(
                title: const Text('تمت المراجعة'),
                value: _today('recent')?.done ?? false,
                onChanged: _busy ? null : (done) => _logRecent(done!),
              ),
            ],
          ]),
        ],
      ],
    );
  }

  Widget _statsTab() {
    final stats = _stats!;
    final ratio = stats.hifzPages == 0
        ? 0.0
        : (stats.memorizedPages / stats.hifzPages).clamp(0.0, 1.0);
    final maxPages = _weeks.fold(1, (n, w) => w.pages > n ? w.pages : n);
    Widget metric(String key, String label, String value, IconData icon) =>
        Card(
          key: ValueKey(key),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 22),
                const SizedBox(height: 8),
                Text(value, style: Theme.of(context).textTheme.headlineSmall),
                Text(label),
              ],
            ),
          ),
        );
    return ListView(
      key: const ValueKey('stats-dashboard'),
      padding: const EdgeInsets.all(12),
      children: [
        if (_review != null || _quick != null || _hifz != null)
          Card(
            key: const ValueKey('stats-streak'),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_review != null) ...[
                    Text(
                      '🔥 ${arabicDigits(stats.weekStreak)} أسابيع',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const Text('سلسلة أسابيع المراجعة'),
                    const SizedBox(height: 12),
                    Text(
                      'مراجعة · ${_weekCount('review', _review?.daysPerWeek ?? 7)}',
                    ),
                  ],
                  if (_quick != null)
                    Text(
                      'نظرة سريعة · ${_weekCount('quick', _quick!.daysPerWeek)}',
                    ),
                  if (_hifz != null)
                    Text('حفظ · ${_weekCount('hifz', _hifzDays)}'),
                ],
              ),
            ),
          ),
        if (_review != null)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: metric(
                  'stats-cycles',
                  'ختمات',
                  arabicDigits(stats.reviewCycles),
                  Icons.menu_book_outlined,
                ),
              ),
              Expanded(
                child: metric(
                  'stats-pages',
                  'صفحات المراجعة',
                  arabicDigits(stats.pagesReviewed),
                  Icons.auto_stories_outlined,
                ),
              ),
            ],
          ),
        if (_hifz != null)
          _card('تقدم الحفظ', [
            Text(
              'الحفظ: ${arabicDigits(stats.memorizedPages)} / ${arabicDigits(stats.hifzPages)} صفحة',
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              key: const ValueKey('hifz-progress'),
              value: ratio,
              minHeight: 10,
              borderRadius: BorderRadius.circular(6),
              semanticsLabel: 'تقدم الحفظ',
              semanticsValue: '${(ratio * 100).round()}%',
            ),
            const SizedBox(height: 8),
            Text('${arabicDigits((ratio * 100).round())}٪'),
          ]),
        if (_hifz != null)
          metric(
            'stats-recent',
            'مراجعات المحفوظ الجديد',
            arabicDigits(stats.recentDays),
            Icons.done_all,
          ),
        if (_review != null)
          _card('صفحات المراجعة في الأسابيع الأخيرة', [
            for (var i = 0; i < _weeks.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    SizedBox(
                      width: 92,
                      child: Text(
                        localDate(_weeks[i].first)
                            .split('-')
                            .map((s) => arabicDigits(int.parse(s)))
                            .join('/'),
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: LinearProgressIndicator(
                        key: ValueKey('week-bar-$i'),
                        value: _weeks[i].pages / maxPages,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                        semanticsLabel: 'صفحات الأسبوع',
                        semanticsValue:
                            '${(100 * _weeks[i].pages / maxPages).round()}%',
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 32,
                      child: Text(
                        arabicDigits(_weeks[i].pages),
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              ),
          ]),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الورد'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'اليوم'),
              Tab(text: 'الإحصائيات'),
              Tab(text: 'الخطة'),
            ],
          ),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  if (_error != null)
                    TextButton(onPressed: _load, child: Text(_error!)),
                  if (_busy) const LinearProgressIndicator(),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _todayTab(),
                        _stats == null ? const SizedBox() : _statsTab(),
                        SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _PlanCard.review(
                                key: ValueKey(
                                  jsonEncode([
                                    if (_review != null)
                                      [
                                        for (final r in _review!.ranges)
                                          [r.first, r.last],
                                      ],
                                    _review?.pagesPerDay,
                                    _review?.daysPerWeek,
                                    _review?.start,
                                    _review?.startDate,
                                    _review?.startAt,
                                  ]),
                                ),
                                review: _review,
                                now: widget.now,
                                currentPage: _reviewPosition,
                                quran: widget.quran,
                                busy: _busy,
                                save: (data) => _write(
                                  () => widget.repository.save(
                                    SyncKind.plan,
                                    'review',
                                    data,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              _PlanCard.review(
                                key: ValueKey(
                                  'quick-${jsonEncode([
                                    if (_quick != null) [
                                        for (final r in _quick!.ranges) [r.first, r.last],
                                      ],
                                    _quick?.pagesPerDay,
                                    _quick?.daysPerWeek,
                                    _quick?.start,
                                    _quick?.startDate,
                                    _quick?.startAt,
                                  ])}',
                                ),
                                kind: 'quick',
                                review: _quick,
                                now: widget.now,
                                currentPage: _quickPosition,
                                quran: widget.quran,
                                busy: _busy,
                                save: (data) => _write(
                                  () => widget.repository.save(
                                    SyncKind.plan,
                                    'quick',
                                    data,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              _PlanCard.hifz(
                                key: ValueKey(
                                  jsonEncode([
                                    if (_hifz != null)
                                      [
                                        for (final r in _hifz!.ranges)
                                          [r.first, r.last],
                                      ],
                                    _hifz?.unit.name,
                                    _hifz?.recentPages,
                                    _hifzDays,
                                  ]),
                                ),
                                hifz: _hifz,
                                hifzDays: _hifzDays,
                                quran: widget.quran,
                                busy: _busy,
                                save: (data) => _write(
                                  () => widget.repository.save(
                                    SyncKind.plan,
                                    'hifz',
                                    data,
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
    ),
  );
}

class _PlanCard extends StatefulWidget {
  const _PlanCard.review({
    super.key,
    this.kind = 'review',
    required this.review,
    required DateTime Function() this.now,
    required this.currentPage,
    required this.quran,
    required this.busy,
    required this.save,
  }) : hifz = null,
       hifzDays = 5,
       isReview = true;
  const _PlanCard.hifz({
    super.key,
    required this.hifz,
    required this.hifzDays,
    required this.quran,
    required this.busy,
    required this.save,
  }) : review = null,
       now = null,
       currentPage = null,
       kind = 'hifz',
       isReview = false;
  final bool isReview;
  final String kind;
  final ReviewPlan? review;
  final DateTime Function()? now;
  final int? currentPage;
  final HifzPlan? hifz;
  final int hifzDays;
  final QuranWords quran;
  final bool busy;
  final Future<bool> Function(Map<String, Object?>) save;
  @override
  State<_PlanCard> createState() => _PlanCardState();
}

typedef _RangeRow = ({TextEditingController from, TextEditingController to});

class _PlanCardState extends State<_PlanCard> {
  final _form = GlobalKey<FormState>();
  final _rows = <_RangeRow>[];
  final _start = TextEditingController();
  late final TextEditingController _amount, _recent;
  late int _days;
  late HifzUnit _unit;
  String get _kind => widget.kind;
  bool get _exists =>
      widget.isReview ? widget.review != null : widget.hifz != null;
  String get _name => _kind == 'quick'
      ? 'خطة النظرة السريعة'
      : widget.isReview
      ? 'خطة المراجعة'
      : 'خطة الحفظ';

  @override
  void initState() {
    super.initState();
    final ranges = widget.review?.ranges ?? widget.hifz?.ranges ?? [];
    for (final r in ranges) {
      _addRow(arabicDigits(r.first), arabicDigits(r.last));
    }
    if (_rows.isEmpty) _addRow('', '');
    _amount = TextEditingController(
      text: arabicDigits(widget.review?.pagesPerDay ?? 10),
    );
    _recent = TextEditingController(
      text: arabicDigits(widget.hifz?.recentPages ?? 10),
    );
    _days = widget.isReview ? widget.review?.daysPerWeek ?? 5 : widget.hifzDays;
    _unit = widget.hifz?.unit ?? HifzUnit.half;
  }

  void _addRow(String from, String to) => _rows.add((
    from: TextEditingController(text: from),
    to: TextEditingController(text: to),
  ));

  void _removeRow(_RangeRow row) {
    if (_rows.length == 1) {
      setState(() {
        row.from.clear();
        row.to.clear();
      });
      return;
    }
    setState(() => _rows.remove(row));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      row.from.dispose();
      row.to.dispose();
    });
  }

  @override
  void dispose() {
    for (final row in _rows) {
      row.from.dispose();
      row.to.dispose();
    }
    for (final c in [_start, _amount, _recent]) {
      c.dispose();
    }
    super.dispose();
  }

  static int? _page(String text) {
    final n = readNumber(text);
    return n == null || n < 1 || n > 604 ? null : n;
  }

  List<List<int>> _ranges() => [
    for (final row in _rows)
      if (_page(row.from.text) case final a?)
        if (_page(row.to.text) case final b? when a <= b) [a, b],
  ];

  String? _surah(String text, {required bool end}) {
    final page = _page(text);
    if (page == null) return null;
    final index = (end ? widget.quran.pageLast : widget.quran.pageFirst)[page];
    if (index == null) return null;
    final surah = int.parse(widget.quran.words[index].location.split(':')[0]);
    return surahNames[surah - 1];
  }

  String? _pageError(String text) {
    if (text.trim().isEmpty) return 'أدخل رقم الصفحة';
    return _page(text) == null ? 'من ١ إلى ٦٠٤' : null;
  }

  String? _endError(int i) {
    final row = _rows[i];
    final error = _pageError(row.to.text);
    if (error != null) return error;
    final a = _page(row.from.text), b = _page(row.to.text)!;
    if (a == null) return null;
    if (b < a) return 'لا تقل عن صفحة البداية';
    for (final other in _rows.take(i)) {
      final x = _page(other.from.text), y = _page(other.to.text);
      if (x != null && y != null && a <= y && b >= x) {
        return 'يتداخل مع نطاق آخر';
      }
    }
    return null;
  }

  Widget _rangeRow(int i) {
    final row = _rows[i];
    Widget end(String key, String label, TextEditingController c, bool last) =>
        Expanded(
          child: TextFormField(
            key: ValueKey('$_kind-$key-$i'),
            controller: c,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: label,
              helperText: _surah(c.text, end: last) ?? ' ',
            ),
            onChanged: (_) => setState(() {}),
            validator: (v) => last ? _endError(i) : _pageError(v!),
          ),
        );
    return KeyedSubtree(
      key: ObjectKey(row),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          end('from', 'من صفحة', row.from, false),
          const SizedBox(width: 12),
          end('to', 'إلى صفحة', row.to, true),
          IconButton(
            key: ValueKey('$_kind-remove-$i'),
            tooltip: 'حذف النطاق',
            icon: const Icon(Icons.close),
            onPressed: () => _removeRow(row),
          ),
        ],
      ),
    );
  }

  Widget _number(String key, String label, TextEditingController c, int min) =>
      TextFormField(
        key: ValueKey(key),
        controller: c,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: label),
        validator: (v) {
          final n = readNumber(v!);
          return n == null || n < min || n > 604
              ? 'من ${arabicDigits(min)} إلى ٦٠٤'
              : null;
        },
      );

  Widget _startField() => TextFormField(
    key: ValueKey('$_kind-start'),
    controller: _start,
    keyboardType: TextInputType.number,
    decoration: InputDecoration(
      labelText: _kind == 'quick'
          ? 'أبدأ النظرة السريعة من صفحة (اختياري)'
          : 'أبدأ المراجعة من صفحة (اختياري)',
      hintText: widget.currentPage == null
          ? null
          : 'الموضع الحالي ${arabicDigits(widget.currentPage!)}',
    ),
    validator: (value) {
      if (value!.trim().isEmpty) return null;
      final page = readNumber(value);
      return page != null && _ranges().any((r) => r[0] <= page && page <= r[1])
          ? null
          : _kind == 'quick'
          ? 'اختر صفحة من نطاق النظرة السريعة'
          : 'اختر صفحة من نطاق المراجعة';
    },
  );

  Widget _unitField() => DropdownButtonFormField<HifzUnit>(
    initialValue: _unit,
    decoration: const InputDecoration(labelText: 'مقدار الحفظ'),
    items: [
      for (final (i, label) in [
        'صفحة',
        'نصف صفحة',
        'ربع صفحة',
        'آية',
        'آيتان',
      ].indexed)
        DropdownMenuItem(value: HifzUnit.values[i], child: Text(label)),
    ],
    onChanged: (v) => _unit = v!,
  );

  Widget _daysField() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('أيام في الأسبوع', style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 4),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (var d = 1; d <= 7; d++)
            ChoiceChip(
              key: ValueKey('$_kind-day-$d'),
              label: Text(arabicDigits(d)),
              selected: _days == d,
              showCheckmark: false,
              onSelected: (_) => setState(() => _days = d),
            ),
        ],
      ),
    ],
  );

  Map<String, Object?> _data() {
    final ranges = _ranges();
    if (!widget.isReview) {
      return {
        'ranges': ranges,
        'unit': _unit.name,
        'recent': readNumber(_recent.text)!,
        'days': _days,
      };
    }
    final review = widget.review;
    final start = readNumber(_start.text);
    final now = widget.now!();
    return {
      'ranges': ranges,
      'amount': readNumber(_amount.text)!,
      'days': _days,
      if (start != null) ...{
        'start': start,
        'startDate': localDate(now),
        'startAt': now.millisecondsSinceEpoch,
      } else if (review?.start != null) ...{
        'start': review!.start,
        'startDate': review.startDate,
        'startAt': review.startAt,
      },
    };
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    if (!await widget.save(_data())) return;
    if (mounted) _start.clear();
    messenger.showSnackBar(const SnackBar(content: Text('حُفظت الخطة')));
  }

  Future<void> _remove() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('حذف $_name؟'),
        content: const Text('يبقى سجل الأيام السابقة كما هو.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed == true) await widget.save({'removed': true});
  }

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _kind == 'quick'
                    ? 'نظرة سريعة'
                    : widget.isReview
                    ? 'مراجعة'
                    : 'حفظ جديد',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                _kind == 'quick'
                    ? 'نطاقات النظرة السريعة'
                    : widget.isReview
                    ? 'نطاقات المراجعة'
                    : 'نطاقات الحفظ',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              for (var i = 0; i < _rows.length; i++) _rangeRow(i),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: ValueKey('$_kind-add-range'),
                  onPressed: () => setState(() => _addRow('', '')),
                  icon: const Icon(Icons.add),
                  label: const Text('إضافة نطاق'),
                ),
              ),
              if (widget.isReview) ...[
                _startField(),
                _number('$_kind-amount', 'صفحات في اليوم', _amount, 1),
              ] else ...[
                _unitField(),
                _number('hifz-window', 'نافذة المراجعة (صفحات)', _recent, 0),
              ],
              const SizedBox(height: 12),
              _daysField(),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      key: ValueKey('$_kind-save'),
                      onPressed: widget.busy ? null : _save,
                      child: Text('حفظ $_name'),
                    ),
                  ),
                  if (_exists) ...[
                    const SizedBox(width: 12),
                    OutlinedButton(
                      key: ValueKey('$_kind-delete'),
                      onPressed: widget.busy ? null : _remove,
                      style: OutlinedButton.styleFrom(foregroundColor: error),
                      child: Text('حذف $_name'),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

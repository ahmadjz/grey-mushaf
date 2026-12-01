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
  ReviewPlan? _review;
  HifzPlan? _hifz;
  int _hifzDays = 5;
  List<DayLog> _logs = [];
  bool _loading = true, _busy = false, _extra = false;
  String? _error;
  int _revision = 0;
  int? _reviewPosition;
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
      ReviewPlan? review;
      HifzPlan? hifz;
      for (final row in plans) {
        final d = row['data'] as Map;
        final ranges = [
          for (final r in d['ranges'] as List)
            PageRange((r as List)[0] as int, r[1] as int),
        ];
        if (row['kind'] == 'review') {
          review = ReviewPlan(
            ranges,
            d['amount'] as int,
            d['days'] as int,
            start: d['start'] as int?,
            startDate: d['startDate'] as String?,
            startAt: d['startAt'] as int?,
          );
        } else if (row['kind'] == 'hifz') {
          hifz = HifzPlan(
            ranges,
            HifzUnit.values.byName(d['unit'] as String),
            d['recent'] as int,
          );
          _hifzDays = d['days'] as int? ?? 5;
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
    final n = kind == 'review' ? _stats!.thisWeek : _stats!.hifzThisWeek;
    return 'هذا الأسبوع ${arabicDigits(n)}/${arabicDigits(target)}';
  }

  Future<void> _logReview(List<int> target) async {
    final date = localDate(widget.now());
    final plan = _review!;
    final all = ({...rangePages(plan.ranges), ..._promotedPages}).toList()
      ..sort();
    final start = target.first;
    var input = arabicDigits((_today('review')?.pages ?? target).last);
    String? error;
    final pages = await showDialog<List<int>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('إلى أي صفحة قرأت؟'),
            content: TextFormField(
              initialValue: input,
              onChanged: (value) => input = value,
              key: const ValueKey('review-end'),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'صفحة النهاية',
                errorText: error,
              ),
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
                    update(() => error = 'اختر صفحة من نطاق المراجعة');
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
        () => widget.repository.save(SyncKind.dayLog, 'review', {
          'pages': pages,
          'at': widget.now().millisecondsSinceEpoch,
        }, date: date),
      );
    }
  }

  Widget _todayTab() {
    if (_review == null && _hifz == null) {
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
                  onPressed: _busy
                      ? null
                      : () => _write(() async {
                          final next = completed == null
                              ? portion
                              : completed.extend(portion).portion!;
                          await widget.repository.save(
                            SyncKind.dayLog,
                            'hifz',
                            {'start': next.start, 'end': next.end},
                            date: _date,
                          );
                          _extra = false;
                        }),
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
                onChanged: _busy
                    ? null
                    : (done) => _write(
                        () => widget.repository.save(
                          SyncKind.dayLog,
                          'recent',
                          {'done': done!},
                          date: _date,
                        ),
                      ),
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
        if (_review != null || _hifz != null)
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
                        _PlanEditor(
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
                          review: _review,
                          now: widget.now,
                          currentPage: _reviewPosition,
                          hifz: _hifz,
                          hifzDays: _hifzDays,
                          busy: _busy,
                          save: (review, hifz) => _write(() async {
                            if (review != null) {
                              await widget.repository.save(
                                SyncKind.plan,
                                'review',
                                review,
                              );
                            }
                            if (hifz != null) {
                              await widget.repository.save(
                                SyncKind.plan,
                                'hifz',
                                hifz,
                              );
                            }
                          }),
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

class _PlanEditor extends StatefulWidget {
  const _PlanEditor({
    super.key,
    required this.review,
    required this.now,
    required this.currentPage,
    required this.hifz,
    required this.hifzDays,
    required this.busy,
    required this.save,
  });
  final ReviewPlan? review;
  final DateTime Function() now;
  final int? currentPage;
  final HifzPlan? hifz;
  final int hifzDays;
  final bool busy;
  final Future<bool> Function(Map<String, Object?>?, Map<String, Object?>?)
  save;
  @override
  State<_PlanEditor> createState() => _PlanEditorState();
}

class _PlanEditorState extends State<_PlanEditor> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _review,
      _start,
      _amount,
      _days,
      _hifz,
      _recent,
      _hifzDays;
  late HifzUnit _unit;
  String ranges(List<PageRange>? r) =>
      r
          ?.map((r) => '${arabicDigits(r.first)}-${arabicDigits(r.last)}')
          .join('، ') ??
      '';
  @override
  void initState() {
    super.initState();
    _start = TextEditingController();
    _review = TextEditingController(text: ranges(widget.review?.ranges));
    _hifz = TextEditingController(text: ranges(widget.hifz?.ranges));
    _amount = TextEditingController(
      text: arabicDigits(widget.review?.pagesPerDay ?? 10),
    );
    _days = TextEditingController(
      text: arabicDigits(widget.review?.daysPerWeek ?? 5),
    );
    _recent = TextEditingController(
      text: arabicDigits(widget.hifz?.recentPages ?? 10),
    );
    _hifzDays = TextEditingController(text: arabicDigits(widget.hifzDays));
    _unit = widget.hifz?.unit ?? HifzUnit.half;
  }

  @override
  void dispose() {
    for (final c in [
      _review,
      _start,
      _amount,
      _days,
      _hifz,
      _recent,
      _hifzDays,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  List<List<int>>? parseRanges(String text) {
    if (text.trim().isEmpty) return [];
    final result = <List<int>>[];
    for (final part in text.split(RegExp('[,،]'))) {
      final ends = part.trim().split(RegExp('[-–]'));
      if (ends.length != 2) return null;
      final a = readNumber(ends[0].trim()), b = readNumber(ends[1].trim());
      if (a == null || b == null || a < 1 || b > 604 || a > b) return null;
      if (result.any((r) => a <= r[1] && b >= r[0])) return null;
      result.add([a, b]);
    }
    return result;
  }

  Widget field(
    String key,
    String label,
    TextEditingController c, {
    bool ranges = false,
    TextEditingController? planRanges,
    int min = 1,
    int max = 604,
  }) => TextFormField(
    key: ValueKey(key),
    controller: c,
    keyboardType: ranges ? TextInputType.text : TextInputType.number,
    decoration: InputDecoration(labelText: label),
    validator: (v) {
      if (ranges) {
        return parseRanges(v!) == null
            ? 'نطاقات من ١ إلى ٦٠٤ دون تداخل، مثل ١-٤٠٤، ٥١٥-٥٣٧'
            : null;
      }
      if (planRanges?.text.trim().isEmpty ?? false) return null;
      final n = readNumber(v!);
      return n == null || n < min || n > max
          ? 'من ${arabicDigits(min)} إلى ${arabicDigits(max)}'
          : null;
    },
  );
  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('مراجعة'),
        field(
          'review-ranges',
          'نطاقات المراجعة (من-إلى، من-إلى)',
          _review,
          ranges: true,
        ),
        TextFormField(
          key: const ValueKey('review-start'),
          controller: _start,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'أبدأ المراجعة من صفحة',
            hintText: widget.currentPage == null
                ? null
                : 'الموضع الحالي ${arabicDigits(widget.currentPage!)}',
          ),
          validator: (value) {
            if (value!.trim().isEmpty) return null;
            final page = readNumber(value);
            final ranges = parseRanges(_review.text);
            return page != null &&
                    ranges != null &&
                    rangePages([for (final r in ranges) PageRange(r[0], r[1])])
                        .contains(page)
                ? null
                : 'اختر صفحة من نطاق المراجعة';
          },
        ),
        field('review-amount', 'صفحات في اليوم', _amount, planRanges: _review),
        field(
          'review-days',
          'أيام المراجعة في الأسبوع',
          _days,
          max: 7,
          planRanges: _review,
        ),
        const SizedBox(height: 20),
        const Text('حفظ جديد'),
        field(
          'hifz-ranges',
          'نطاقات الحفظ (من-إلى، من-إلى)',
          _hifz,
          ranges: true,
        ),
        DropdownButtonFormField<HifzUnit>(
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
        ),
        field(
          'hifz-window',
          'نافذة المراجعة (صفحات)',
          _recent,
          min: 0,
          planRanges: _hifz,
        ),
        field(
          'hifz-days',
          'أيام الحفظ في الأسبوع',
          _hifzDays,
          max: 7,
          planRanges: _hifz,
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: widget.busy
              ? null
              : () async {
                  if (!_form.currentState!.validate()) return;
                  final review = parseRanges(_review.text)!,
                      hifz = parseRanges(_hifz.text)!;
                  final now = widget.now();
                  final start = readNumber(_start.text);
                  final saved = await widget.save(
                    review.isEmpty
                        ? null
                        : {
                            'ranges': review,
                            'amount': readNumber(_amount.text)!,
                            'days': readNumber(_days.text)!,
                            if (start != null) ...{
                              'start': start,
                              'startDate': localDate(now),
                              'startAt': now.millisecondsSinceEpoch,
                            } else if (widget.review?.start != null) ...{
                              'start': widget.review!.start,
                              'startDate': widget.review!.startDate,
                              'startAt': widget.review!.startAt,
                            },
                          },
                    hifz.isEmpty
                        ? null
                        : {
                            'ranges': hifz,
                            'unit': _unit.name,
                            'recent': readNumber(_recent.text)!,
                            'days': readNumber(_hifzDays.text)!,
                          },
                  );
                  if (saved && context.mounted) {
                    _start.clear();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('حُفظت الخطة')),
                    );
                  }
                },
          child: const Text('حفظ الخطة'),
        ),
      ],
    ),
  );
}

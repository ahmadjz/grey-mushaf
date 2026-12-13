import 'package:flutter/material.dart';

import 'mushaf_index.dart';
import 'mutashabihat.dart';
import 'navigation_screen.dart';
import 'quran_index.dart';

class MutashabihatScreen extends StatefulWidget {
  const MutashabihatScreen({
    super.key,
    required this.data,
    required this.texts,
    required this.index,
    required this.location,
    this.blackWhite = false,
  });
  final MutashabihatData data;
  final QuranCells texts;
  final QuranIndex index;
  final String location;
  final bool blackWhite;
  @override
  State<MutashabihatScreen> createState() => _MutashabihatScreenState();
}

class _MutashabihatScreenState extends State<MutashabihatScreen> {
  int _filter = 0;
  Set<int> _surahs = {};
  late final _parts = widget.location.split(':').map(int.parse).toList();
  late final _origin = '${_parts[0]}:${_parts[1]}';
  late final _places = widget.data.places(widget.location);
  late final _explanations = widget.data
      .explanationsAt(widget.location)
      .toList();

  Future<void> _chooseSurahs() async {
    final selected = Set<int>.of(_surahs);
    final allSurahs = List.generate(surahNames.length, (i) => i + 1);
    var query = '';
    final choice = await showDialog<Set<int>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) {
          final number = readNumber(query);
          final visible = query.isEmpty
              ? allSurahs
              : number == null
              ? surahsNamed(query)
              : [if (number >= 1 && number <= surahNames.length) number];
          final landscape =
              MediaQuery.orientationOf(context) == Orientation.landscape;
          return AlertDialog(
            title: landscape ? null : const Text('سور مختارة'),
            semanticLabel: landscape ? 'سور مختارة' : null,
            insetPadding: landscape
                ? const EdgeInsets.symmetric(horizontal: 40)
                : null,
            contentPadding: EdgeInsets.fromLTRB(24, landscape ? 0 : 12, 24, 0),
            actionsPadding: landscape
                ? const EdgeInsets.symmetric(horizontal: 16)
                : null,
            content: SizedBox(
              width: 350,
              height: 400,
              child: Flex(
                direction: landscape ? Axis.horizontal : Axis.vertical,
                crossAxisAlignment: landscape
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.center,
                children: [
                  Flexible(
                    flex: landscape ? 2 : 0,
                    child: TextField(
                      key: const ValueKey('mutashabihat-surah-search'),
                      decoration: const InputDecoration(
                        labelText: 'ابحث عن سورة',
                      ),
                      onChanged: (value) => update(() => query = value.trim()),
                    ),
                  ),
                  if (landscape) const SizedBox(width: 12),
                  Expanded(
                    flex: landscape ? 3 : 1,
                    child: visible.isEmpty
                        ? const Center(child: Text('لا توجد سور مطابقة'))
                        : ListView.builder(
                            key: ValueKey(query),
                            itemCount: visible.length,
                            itemBuilder: (_, i) {
                              final surah = visible[i];
                              return CheckboxListTile(
                                key: ValueKey('mutashabihat-surah-$surah'),
                                title: Text(surahNames[surah - 1]),
                                value: selected.contains(surah),
                                onChanged: (on) => update(() {
                                  on!
                                      ? selected.add(surah)
                                      : selected.remove(surah);
                                }),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إلغاء'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, selected),
                child: const Text('تم'),
              ),
            ],
          );
        },
      ),
    );
    if (choice != null && mounted) {
      setState(() {
        _filter = 1;
        _surahs = choice;
      });
    }
  }

  Widget _ayah(String location, Set<int> diff, {bool origin = false}) {
    final parts = location.split(':').map(int.parse).toList();
    final cells = widget.texts.cells[location]!;
    final keys = cells.keys.map(int.parse).toList()..sort();
    final theme = Theme.of(context);
    return ListTile(
      key: ValueKey('mutashabihat-ayah-$location'),
      title: Text('${surahNames[parts[0] - 1]} ${parts[1]}'),
      subtitle: Text.rich(
        TextSpan(
          children: [
            for (final cell in keys)
              TextSpan(
                text: '${cells['$cell']}${cell == keys.last ? '' : ' '}',
                style: diff.contains(cell)
                    ? (widget.blackWhite
                          ? const TextStyle(
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.underline,
                            )
                          : TextStyle(color: theme.colorScheme.primary))
                    : null,
              ),
          ],
        ),
        style: theme.textTheme.titleLarge,
      ),
      onTap: origin
          ? null
          : () => Navigator.pop<NavTarget>(context, (
              page: widget.index.pageOf(parts[0], parts[1])!,
              surah: parts[0],
              ayah: parts[1],
            )),
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = _places.keys.where((ayah) => ayah != _origin).toList()
      ..sort((a, b) {
        final x = a.split(':').map(int.parse).toList(),
            y = b.split(':').map(int.parse).toList();
        return x[0] != y[0] ? x[0].compareTo(y[0]) : x[1].compareTo(y[1]);
      });
    final shown = all.where((ayah) {
      final surah = int.parse(ayah.split(':')[0]);
      return _filter == 2 ||
          (_filter == 0 ? surah == _parts[0] : _surahs.contains(surah));
    }).toList();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('المتشابهات')),
        body: ListView(
          children: [
            Column(
              key: const ValueKey('mutashabihat-origin'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('الآية التي أنت فيها'),
                ),
                _ayah(_origin, _places[_origin] ?? {}, origin: true),
              ],
            ),
            if (_explanations.isNotEmpty)
              _ExplanationSection(
                key: PageStorageKey(
                  'mutashabihat-explanations-${widget.location}',
                ),
                items: _explanations,
              ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (i, label) in [
                    (0, 'السورة'),
                    (1, 'سور مختارة'),
                    (2, 'القرآن كله'),
                  ])
                    ChoiceChip(
                      label: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(label),
                      ),
                      selected: _filter == i,
                      onSelected: (_) {
                        if (i == 1) {
                          _chooseSurahs();
                        } else {
                          setState(() => _filter = i);
                        }
                      },
                    ),
                ],
              ),
            ),
            if (shown.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  all.isEmpty
                      ? 'لا توجد متشابهات مسجلة لهذه الكلمة'
                      : 'لا توجد متشابهات ضمن السور المختارة',
                ),
              ),
            for (final ayah in shown) _ayah(ayah, _places[ayah]!),
          ],
        ),
      ),
    );
  }
}

class _ExplanationSection extends StatelessWidget {
  const _ExplanationSection({super.key, required this.items});

  final List<MutashabihatExplanation> items;

  @override
  Widget build(BuildContext context) => ExpansionTile(
    title: const Text('وجه الاختلاف'),
    children: [
      for (final (index, item) in items.indexed) ...[
        ListTile(
          title: Text(
            item.bookTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          subtitle: Text(
            item.ayahs
                .map((ayah) {
                  final parts = ayah.split(':');
                  return '${surahNames[int.parse(parts.first) - 1]} ${parts.last}';
                })
                .join('، '),
          ),
        ),
        for (final (part, label, content) in [
          ('quote', 'نص المؤلف', item.quote),
          ('summary', 'ملخص بالذكاء الاصطناعي', item.summary),
        ])
          ExpansionTile(
            key: PageStorageKey('mutashabihat-explanation-$index-$part'),
            tilePadding: const EdgeInsetsDirectional.only(start: 32, end: 16),
            childrenPadding: const EdgeInsetsDirectional.fromSTEB(
              32,
              0,
              16,
              12,
            ),
            expandedAlignment: AlignmentDirectional.centerStart,
            title: Text(label),
            children: [Text(content)],
          ),
        if (index < items.length - 1) const Divider(height: 1),
      ],
    ],
  );
}

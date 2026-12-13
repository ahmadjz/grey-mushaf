import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:greymushaf/mutashabihat.dart';
import 'package:greymushaf/quran_index.dart';

const milakFirstQuote = 'الذبح منبئ عن القتل وصفته';
const milakFirstSummary = 'الذبح يبين كيفية القتل، والقتل أوجز في الأعراف.';
const milakSecondQuote = 'نص تجريبي للمسألة الثالثة في سورة إبراهيم.';
const milakSecondSummary = 'ملخص تجريبي لمسألة العطف في سورة إبراهيم.';

Map<String, dynamic> explanationsPayload({
  bool legacy = false,
  bool malformed = false,
  bool nullExplanations = false,
}) {
  Map<String, String> source(String id, String ref, {String type = 'book'}) => {
    'id': id,
    'type': type,
    'ref': ref,
    'locator': 'ص 33',
  };
  Map<String, Object> member(
    String ayah,
    int from,
    int to,
    List<String> sources, {
    int? diff,
  }) => {
    'ayah': ayah,
    'ranges': [
      [from, to],
    ],
    'source_ids': sources,
    if (diff != null) ...{
      'diff': [
        [diff, diff],
      ],
      'diff_source_ids': sources,
      'diff_evidence': 'Fixture evidence',
    },
  };
  Map<String, Object> explanation(
    Object id,
    List<Object> ayahs,
    String quote,
    String summary,
  ) => {'source_id': id, 'ayahs': ayahs, 'quote': quote, 'summary': summary};

  const alias = 'milak-2a6656a64a0c';
  const milakRef =
      'ابن الزبير الغرناطي، ملاك التأويل القاطع، دار الكتب العلمية';
  const kashf = 'kashf-al-maani';
  const kashfRef = 'ابن جماعة، كشف المعاني في المتشابه من المثاني، دار الوفاء';
  final first = explanation(
    alias,
    ['2:49', '7:141'],
    milakFirstQuote,
    milakFirstSummary,
  );
  const unknown = 'new-book';
  final entries = <Map<String, dynamic>>[
    {
      'id': 'burhan-baqarah-slaughter-conjunction',
      'kind': 'family',
      'status': 'verified',
      'sources': [
        source('milak', milakRef),
        source(alias, milakRef),
        source(
          'durra',
          'الخطيب الإسكافي، درة التنزيل وغرة التأويل، جامعة أم القرى',
        ),
        source(kashf, kashfRef),
        source(
          'burhan',
          'الكرماني، البرهان في توجيه متشابه القرآن، دار الفضيلة',
        ),
        source('owner', 'Memorizer', type: 'memorizer'),
      ],
      'members': [
        member('2:49', 1, 12, [
          alias,
          'milak',
          'durra',
          kashf,
          'burhan',
          'owner',
        ], diff: 9),
        member('7:141', 1, 12, [alias, kashf, 'burhan', 'owner'], diff: 9),
        member('14:6', 9, 20, ['milak', 'durra', kashf, 'burhan'], diff: 17),
      ],
      if (nullExplanations)
        'explanations': null
      else if (!legacy)
        'explanations': [
          first,
          explanation(
            'milak',
            ['2:49', '14:6'],
            milakSecondQuote,
            milakSecondSummary,
          ),
          explanation('durra', ['2:49', '14:6'], 'نص الدرة', 'ملخص الدرة'),
          explanation(
            kashf,
            ['2:49', '7:141', '14:6'],
            'نص الكشف',
            'ملخص الكشف',
          ),
          if (malformed) ...[
            {...first},
            {
              ...first,
              'ayahs': ['7:141', '2:49'],
            },
            explanation(
              'durra',
              ['2:49', '7:141'],
              'unsupported scope',
              'summary',
            ),
            explanation(
              alias,
              ['2:49', '4:25'],
              'outside the entry',
              'summary',
            ),
            explanation('missing', ['2:49'], 'unknown citation', 'summary'),
            explanation(42, ['2:49'], 'invalid citation', 'summary'),
            explanation('owner', ['2:49'], 'non-book citation', 'summary'),
            explanation(alias, ['2:49'], ' \n ', 'blank quote'),
            explanation(alias, ['2:49'], 'blank summary', ' \t '),
            explanation(alias, [], 'empty scope', 'summary'),
            explanation(alias, ['2:49', '2:49'], 'duplicate ayah', 'summary'),
            explanation(alias, ['2:49', 42], 'invalid ayah', 'summary'),
            null,
          ],
        ],
    },
    {
      'id': 'overlapping-word',
      'kind': 'pair',
      'status': 'verified',
      'sources': [source('burhan', 'الكرماني، البرهان في توجيه متشابه القرآن')],
      'members': [
        member('2:49', 9, 9, ['burhan']),
        member('4:25', 1, 1, ['burhan']),
      ],
      if (!legacy)
        'explanations': [
          explanation('burhan', ['2:49'], 'نص البرهان', 'ملخص البرهان'),
        ],
    },
    {
      'id': 'different-word',
      'kind': 'pair',
      'status': 'verified',
      'sources': [source(unknown, 'اسم المؤلف، عنوان الكتاب، بيانات الطبعة')],
      'members': [
        member('2:49', 13, 13, [unknown]),
        member('4:25', 2, 2, [unknown]),
      ],
      if (!legacy)
        'explanations': [
          explanation(unknown, ['2:49'], 'نص آخر', 'ملخص آخر'),
        ],
    },
    {
      'id': 'scope-excludes-origin',
      'kind': 'pair',
      'status': 'verified',
      'sources': [source(kashf, kashfRef)],
      'members': [
        member('2:49', 14, 14, [kashf]),
        member('4:25', 3, 3, [kashf]),
      ],
      if (!legacy)
        'explanations': malformed
            ? 'Invalid optional list'
            : [
                explanation(kashf, ['4:25'], 'نص في النساء', 'ملخص في النساء'),
              ],
    },
  ];
  final byWord = <String, List<String>>{}, bySurah = <String, Set<String>>{};
  for (final entry in entries) {
    final id = entry['id'] as String;
    for (final member in entry['members'] as List<Map<String, Object>>) {
      final ayah = member['ayah'] as String;
      bySurah.putIfAbsent(ayah.split(':').first, () => {}).add(id);
      for (final [from, to] in member['ranges'] as List<List<int>>) {
        for (var word = from; word <= to; word++) {
          byWord.putIfAbsent('$ayah:$word', () => []).add(id);
        }
      }
    }
  }
  return {
    'schema': 1,
    'version': 2,
    'word_system': 'qul-v4-hafs',
    'entries': entries,
    'by_word': byWord,
    'by_surah': bySurah.map((surah, ids) => MapEntry(surah, ids.toList())),
  };
}

Future<({QuranCells texts, QuranIndex index})> loadExplanationFixture() async =>
    (
      texts: QuranCells.fromJson(
        jsonDecode(await rootBundle.loadString('assets/index/cells.json'))
            as Map<String, dynamic>,
      ),
      index: await QuranIndex.load(rootBundle),
    );

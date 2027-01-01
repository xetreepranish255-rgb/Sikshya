import 'general_knowledge.dart';
import 'gk_health.dart';
import 'gk_nepal.dart';
import 'gk_science.dart';
import 'gk_world.dart';

typedef _Text = (String, String);

/// Every quiz question by topic. Most are built from the tables, so one
/// checked fact gives a question with its wrong answers.
final List<(_Text, List<GkQuestion>)> gkBank = _build();

List<(_Text, List<GkQuestion>)> _build() {
  final hand = {for (final (name, list) in generalKnowledge) name.$2: list};
  final countries = _rows(gkCountries);
  final districts = _rows(gkDistricts);
  final elements = _rows(gkElements);
  final science = hand['Science and health']!;
  bool health(GkQuestion q) => gkHealthFacts.contains(q.question.$2);
  return [
    (
      const ('स्वास्थ्य', 'Health'),
      _unique([
        ...science.where(health),
        ..._singles(gkHealthSingles),
        for (final l in gkHealthLists) ..._list(l),
      ]),
    ),
    (
      const ('विज्ञान', 'Science'),
      _unique([
        ...science.where((q) => !health(q)),
        ..._singles(gkScienceSingles),
        for (final l in gkScienceLists) ..._list(l),
        ..._ask(('{0}को रासायनिक सङ्केत के हो?', 'What is the chemical symbol of {0}?'), [
          for (final e in elements) ((e[0], e[1].toLowerCase()), (e[2], e[2])),
        ]),
        ..._ask(('{0} कुन तत्त्वको सङ्केत हो?', 'Which element has the symbol {0}?'), [
          for (final e in elements) ((e[2], e[2]), (e[0], e[1])),
        ]),
        ..._ask(('{0}को परमाणु सङ्ख्या कति हो?', 'What is the atomic number of {0}?'), [
          for (final e in elements)
            if (e[3] != '-') ((e[0], e[1].toLowerCase()), (e[3], e[3])),
        ]),
      ]),
    ),
    (
      const ('नेपालको भूगोल', 'Geography of Nepal'),
      _unique([
        ...hand['Nepal']!,
        ..._ask(('{0} जिल्ला कुन प्रदेशमा पर्छ?', 'Which province is {0} District in?'), [
          for (final d in districts) ((d[0], d[1]), gkProvinces[d[4]]!),
        ]),
        ..._ask(('{0} जिल्लाको सदरमुकाम कहाँ छ?', 'What is the headquarters of {0} District?'), [
          for (final d in districts)
            if (d[2] != '-') ((d[0], d[1]), (d[2], d[3])),
        ]),
      ]),
    ),
    (
      const ('संसारको भूगोल', 'World geography'),
      _unique([
        ...hand['World']!,
        ..._ask(('{0}को राजधानी कुन हो?', 'What is the capital of {0}?'), [
          for (final c in countries) ((c[0], c[1]), (c[2], c[3])),
        ]),
        ..._ask(('{0} कुन देशको राजधानी हो?', 'Which country has {0} as its capital?'), [
          for (final c in countries) ((c[2], c[3]), (c[0], _plain(c[1]))),
        ]),
        ..._ask(('{0} कुन महादेशमा पर्छ?', 'Which continent is {0} in?'), [
          for (final c in countries)
            if (c[4] != '-') ((c[0], c[1]), gkContinents[c[4]]!),
        ]),
        ..._ask(('{0}को मुद्रालाई के भनिन्छ?', 'What is the money of {0} called?'), [
          for (final c in countries)
            if (c[5] != '-') ((c[0], c[1]), (c[5], c[6])),
        ]),
      ]),
    ),
    (const ('खेल र संस्कृति', 'Sports and culture'), hand['Sports and culture']!),
  ];
}

/// "the Philippines" stands alone as "The Philippines".
String _plain(String name) => name[0].toUpperCase() + name.substring(1);

List<List<String>> _rows(String table) =>
    [for (final line in table.trim().split('\n')) line.split('|')];

List<GkQuestion> _singles(String table) => [
      for (final r in _rows(table))
        GkQuestion((r[0], r[1]), [for (var i = 2; i < 10; i += 2) (r[i], r[i + 1])]),
    ];

List<GkQuestion> _list(GkList list) => _ask(list.question, [
      for (final r in _rows(list.rows)) ((r[0], r[1]), (r[2], r[3])),
    ]);

/// Turns (subject, answer) pairs into questions. Wrong answers are the right
/// answers of other rows, near ones first, so that they look possible.
List<GkQuestion> _ask(_Text question, List<(_Text, _Text)> facts) => [
      for (final (i, (subject, answer)) in facts.indexed)
        GkQuestion(
          (
            question.$1.replaceFirst('{0}', subject.$1),
            _plain(question.$2.replaceFirst('{0}', subject.$2)),
          ),
          {
            answer,
            for (var step = 1; step < facts.length; step++)
              facts[(i + step * 7) % facts.length].$2,
            // Steps of seven can miss rows when the list is a multiple of it.
            for (final f in facts) f.$2,
          }.take(4).toList(),
        ),
    ];

/// The written questions come first and win over a built one.
List<GkQuestion> _unique(List<GkQuestion> all) {
  final seen = <String>{};
  return [
    for (final q in all)
      if (seen.add(q.question.$2)) q,
  ];
}

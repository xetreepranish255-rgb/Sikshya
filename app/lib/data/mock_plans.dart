import '../core/bs_date.dart';
import '../core/strings.dart';
import 'curriculum.dart';
import 'models.dart';

/// Hand-written sample lessons that stand in for the AI. They are ordinary
/// school science, not text from an official curriculum. Every other part of a
/// unit gets the general outline in [_outline].
/// Each pair is (Nepali, English).
typedef _Text = (String, String);

class _Lesson {
  const _Lesson({
    required this.id,
    required this.title,
    required this.outcome,
    required this.opener,
    required this.concept,
    required this.materials,
    required this.activity,
    required this.observe,
    required this.safety,
    required this.example,
    required this.questions,
  });

  /// The unit and the part of it that this lesson teaches.
  final String id;
  final _Text title;
  final _Text outcome;
  final _Text opener;
  final _Text concept;
  final _Text materials;
  final _Text activity;
  final _Text observe;
  final _Text safety;
  final _Text example;
  final _Text questions;
}

const _lessons = [
  _Lesson(
    id: 'g9-science-7/2',
    title: ('जडत्व र न्युटनको पहिलो नियम', "Inertia and Newton's first law"),
    outcome: (
      'विद्यार्थीले जडत्व आफ्नै शब्दमा बताउन र दैनिक जीवनका दुई उदाहरण दिन सक्नेछन्।',
      'Students can explain inertia in their own words and give two everyday examples.'
    ),
    opener: (
      'बस अचानक रोकिँदा यात्रु किन अगाडि झुक्छन्? दुई जनाको अनुमान सुन्नुहोस्।',
      'Why do passengers lean forward when a bus stops suddenly? Hear two guesses.'
    ),
    concept: (
      'असन्तुलित बल नलागेसम्म स्थिर वस्तु स्थिर रहन्छ र चलिरहेको वस्तु उही वेगमा सिधा चलिरहन्छ। पिण्ड धेरै भए जडत्व पनि धेरै हुन्छ।',
      'Without an unbalanced force, a body at rest stays at rest and a moving body keeps moving straight at the same speed. More mass means more inertia.'
    ),
    materials: ('प्लास्टिकको गिलास, बाक्लो कागज, सिक्का', 'Plastic cup, stiff card, coin'),
    activity: (
      'गिलासमाथि कागज र कागजमाथि सिक्का राख्नुहोस्। कागजलाई छिटो तेर्सो हान्नुहोस्। अर्को पटक बिस्तारै तान्नुहोस्।',
      'Put the card on the cup and the coin on the card. Flick the card away quickly. Next time, pull it slowly.'
    ),
    observe: (
      'छिटो हान्दा सिक्का गिलासमा खस्छ। बिस्तारै तान्दा सिक्का कागजसँगै जान्छ। किन?',
      'With a quick flick the coin drops into the cup. With a slow pull it moves with the card. Why?'
    ),
    safety: (
      'सिसाको गिलास प्रयोग नगर्नुहोस्। कागज कसैको अनुहारतिर नहान्नुहोस्।',
      'Do not use a glass cup. Never flick the card towards a face.'
    ),
    example: (
      'खाली र भरिएको ठेलागाडी: कुन सुरु गर्न र रोक्न गाह्रो हुन्छ? पिण्डसँग जोडेर छलफल गर्नुहोस्।',
      'An empty and a full cart: which is harder to start and to stop? Link the answer to mass.'
    ),
    questions: (
      '१. जडत्व भनेको के हो?\n२. कपडा टकटक्याउँदा धुलो किन झर्छ?\n३. गाडीमा सिट पेटी किन चाहिन्छ?',
      '1. What is inertia?\n2. Why does dust fall when we beat a carpet?\n3. Why do we need seat belts?'
    ),
  ),
  _Lesson(
    id: 'g9-science-7/3',
    title: ('बल र त्वरण (F = ma)', 'Force and acceleration (F = ma)'),
    outcome: (
      'विद्यार्थीले बल, पिण्ड र त्वरणको सम्बन्ध बताउन र F = ma प्रयोग गर्न सक्नेछन्।',
      'Students can describe how force, mass and acceleration are related and use F = ma.'
    ),
    opener: (
      'खाली र किताबले भरिएको झोला उस्तै बलले धकेल्दा कुन छिटो चल्छ?',
      'If you push an empty bag and a bag full of books equally hard, which speeds up more?'
    ),
    concept: (
      'त्वरण बलसँगै बढ्छ र पिण्ड बढ्दा घट्छ। बल = पिण्ड × त्वरण। बलको एकाइ न्युटन (N) हो।',
      'Acceleration grows with force and falls as mass grows. Force = mass × acceleration. The unit of force is the newton (N).'
    ),
    materials: ('खेलौना गाडी, धागो, तीन वटा किताब', 'Toy cart, string, three books'),
    activity: (
      'खाली गाडीलाई धागोले तान्नुहोस्। अब किताब थप्दै उस्तै बलले तान्नुहोस् र चाल तुलना गर्नुहोस्।',
      'Pull the empty cart with the string. Add books one by one, pull equally hard and compare the motion.'
    ),
    observe: (
      'किताब थपिँदै जाँदा गाडीको चाल कसरी बदलियो? तालिकामा लेख्नुहोस्।',
      'How did the motion change as books were added? Record it in a table.'
    ),
    safety: (
      'किताब खुट्टामा नखसोस्। गाडी भुइँमा मात्र चलाउनुहोस्।',
      'Keep the books from falling on feet. Use the cart on the floor only.'
    ),
    example: (
      '२ kg को वस्तुलाई 3 m/s² त्वरण दिन कति बल चाहिन्छ? F = 2 × 3 = 6 N.',
      'What force gives a 2 kg object an acceleration of 3 m/s²? F = 2 × 3 = 6 N.'
    ),
    questions: (
      '१. बलको एकाइ के हो?\n२. ५ kg को वस्तुमा 20 N बल लाग्दा त्वरण कति हुन्छ? (4 m/s²)\n३. भरिएको ट्रक रोक्न किन गाह्रो हुन्छ?',
      '1. What is the unit of force?\n2. A 20 N force acts on a 5 kg object. What is its acceleration? (4 m/s²)\n3. Why is a loaded truck hard to stop?'
    ),
  ),
  _Lesson(
    id: 'g10-science-8/0',
    title: ('चाप र पास्कलको नियम', "Pressure and Pascal's law"),
    outcome: (
      'विद्यार्थीले पास्कलको नियम बताउन र दैनिक जीवनको एउटा प्रयोग पहिचान गर्न सक्नेछन्।',
      "Students can state Pascal's law and recognise one everyday use."
    ),
    opener: (
      'साइकलको पम्प दबाउँदा के हुन्छ? दुई जनालाई सोध्नुहोस्।',
      'What happens when you press a bicycle pump? Ask two students.'
    ),
    concept: (
      'चाप = बल ÷ क्षेत्रफल। बन्द भाँडोको तरलमा दिएको चाप सबै दिशामा बराबर सर्छ।',
      'Pressure = force ÷ area. Pressure applied to an enclosed fluid passes equally in all directions.'
    ),
    materials: ('सियो नभएका दुई सिरिन्ज, पाइप, पानी', 'Two syringes without needles, tube, water'),
    activity: (
      'फरक साइजका सिरिन्ज पानी भरेको पाइपले जोड्नुहोस्। एउटालाई थिचेर अर्को हेर्नुहोस्।',
      'Join two syringes of different sizes with a water-filled tube. Press one and watch the other.'
    ),
    observe: (
      'सानो सिरिन्ज थिच्दा ठूलोले कति बल दियो? कुन बढी सर्‍यो?',
      'When you pressed the small syringe, how strongly did the large one push? Which moved further?'
    ),
    safety: (
      'सियो प्रयोग नगर्नुहोस्। प्रयोग भइसकेका सिरिन्ज नल्याउनुहोस्।',
      'Never use needles or syringes that have been used before.'
    ),
    example: (
      '100 N बल 2 m² मा लाग्दा चाप = 100 ÷ 2 = 50 Pa.',
      'A force of 100 N acts on 2 m². Pressure = 100 ÷ 2 = 50 Pa.'
    ),
    questions: (
      '१. चापको एकाइ के हो?\n२. पास्कलको नियम लेख्नुहोस्।\n३. गाडीको ब्रेकमा यो नियम कसरी काम गर्छ?',
      "1. What is the unit of pressure?\n2. State Pascal's law.\n3. How do vehicle brakes use this law?"
    ),
  ),
  _Lesson(
    id: 'g8-science-1/0',
    title: ('ध्वनि र कम्पन', 'Sound and vibration'),
    outcome: (
      'विद्यार्थीले कम्पनबाट ध्वनि निस्कने र ध्वनिलाई माध्यम चाहिने कुरा बताउन सक्नेछन्।',
      'Students can explain that vibration makes sound and that sound needs a medium.'
    ),
    opener: (
      'बोल्दा घाँटी छुनुहोस्। के महसुस हुन्छ?',
      'Touch your throat while speaking. What do you feel?'
    ),
    concept: (
      'वस्तु कम्पन हुँदा ध्वनि निस्कन्छ। ध्वनि ठोस, तरल र ग्याँसबाट जान्छ, तर शून्यबाट जाँदैन।',
      'Vibrating objects make sound. Sound travels through solids, liquids and gases, but not through a vacuum.'
    ),
    materials: ('कागजका दुई कप, लामो धागो, प्लास्टिकको रुल', 'Two paper cups, long string, plastic ruler'),
    activity: (
      'कपको पिँधमा धागो जोडेर टेलिफोन बनाउनुहोस्। धागो तन्काएर र खुकुलो राखेर बोल्नुहोस्।',
      'Join two cups with string to make a telephone. Speak with the string tight, then loose.'
    ),
    observe: (
      'धागो कहिले राम्रो सुनियो, तन्काउँदा कि खुकुलो हुँदा? किन?',
      'When did you hear better, with the string tight or loose? Why?'
    ),
    safety: (
      'कपमा प्वाल शिक्षकले पार्नुहोस्। कानमा कराउनु हुँदैन।',
      'The teacher makes the holes in the cups. Nobody shouts into an ear.'
    ),
    example: (
      'चन्द्रमामा हावा छैन। त्यहाँ दुई जना नजिकै उभिएर बोले सुनिन्छ? छलफल गर्नुहोस्।',
      'There is no air on the Moon. Could two people standing close hear each other? Discuss.'
    ),
    questions: (
      '१. ध्वनि कसरी निस्कन्छ?\n२. ध्वनि शून्यबाट किन जाँदैन?\n३. कम्पन हुने तीन वस्तु लेख्नुहोस्।',
      '1. How is sound made?\n2. Why can sound not travel through a vacuum?\n3. Name three things that vibrate.'
    ),
  ),
];

_Lesson _lessonFor(CurriculumTopic unit, int part) {
  final id = '${unit.id}/$part';
  for (final l in _lessons) {
    if (l.id == id) return l;
  }
  return _outline(unit, unit.parts[part], id);
}

/// A plain outline the teacher completes. It names the part to teach but states
/// no facts about it, because nobody has written or checked any yet.
_Lesson _outline(CurriculumTopic unit, _Text part, String id) {
  final (ne, en) = part;
  return _Lesson(
    id: id,
    title: ('${unit.titleNe}: $ne', '${unit.title}: $en'),
    outcome: (
      'विद्यार्थीले "$ne" आफ्नै शब्दमा बताउन र एउटा उदाहरण दिन सक्नेछन्।',
      'Students can explain "$en" in their own words and give one example.'
    ),
    opener: (
      '"$ne" बारे विद्यार्थीलाई पहिले नै के थाहा छ? दुई तीन जवाफ पाटीमा लेख्नुहोस्।',
      'What do students already know about "$en"? Write two or three answers on the board.'
    ),
    concept: (
      'पाठ्यपुस्तकको सहायताले "$ne" का मुख्य कुरा बुझाउनुहोस्। यहाँ आफ्ना बुँदा लेख्नुहोस्।',
      'Explain the main points of "$en" with the textbook. Write your own points here.'
    ),
    materials: (
      'पाठ्यपुस्तक, पाटी, कापी। अरू चाहिने सामग्री थप्नुहोस्।',
      'Textbook, board, exercise books. Add anything else you need.'
    ),
    activity: (
      'तीन चार जनाको समूहमा "$ne" सम्बन्धी एउटा काम गराउनुहोस्। कुन काम हो, यहाँ लेख्नुहोस्।',
      'Give groups of three or four one task on "$en". Write the task here.'
    ),
    observe: (
      'हरेक समूहले देखेको वा भेटेको कुरा कापीमा लेखेर कक्षालाई सुनाओस्।',
      'Each group writes down what it saw or found and tells the class.'
    ),
    safety: (
      'शिक्षकले पहिले आफैँ गरेर हेर्नुहोस्। जोखिम हुने सामग्री विद्यार्थीलाई नदिनुहोस्।',
      'Try the activity yourself first. Do not give students anything that could hurt them.'
    ),
    example: (
      'घर वा गाउँ-सहरबाट "$ne" को एउटा उदाहरण खोजेर छलफल गराउनुहोस्।',
      'Find one example of "$en" from home or the community and discuss it.'
    ),
    questions: (
      '१. आज के सिक्नुभयो?\n२. "$ne" को एउटा उदाहरण दिनुहोस्।\n३. कुन कुरा अझै गाह्रो लाग्यो?',
      '1. What did you learn today?\n2. Give one example of "$en".\n3. What is still difficult?'
    ),
  );
}

LessonPlan sampleDraft(
  PlanRequest r, {
  required String id,
  required Set<int> weeklyHolidays,
}) {
  final s = S(r.nepali);
  String pick(_Text t) => r.nepali ? t.$1 : t.$2;

  LessonPlan plan({
    required String title,
    required DateTime endsOn,
    DateTime? startsOn,
    required String outcomes,
    String materials = '',
    String safety = '',
    required List<PlanStep> steps,
    required String assessment,
  }) =>
      LessonPlan(
        id: id,
        kind: r.kind,
        taughtClass: r.taughtClass,
        title: title,
        startsOn: startsOn ?? dayOf(r.startsOn),
        endsOn: endsOn,
        outcomes: outcomes,
        materials: materials,
        safety: safety,
        steps: steps,
        assessment: assessment,
      );

  final units = curriculumFor(r.taughtClass);

  if (r.kind == PlanKind.annual) {
    final year = BsDate.fromAd(r.startsOn)?.year ?? 2083;
    final start = BsDate(year, 1, 1).toAd() ?? dayOf(r.startsOn);
    final hours = units.fold(0, (sum, u) => sum + u.hours);
    final weeks = suggestedWeeks(units);
    return plan(
      title: pick(('वार्षिक योजना', 'Annual plan')),
      startsOn: start,
      endsOn: BsDate(year, 12, 30).toAd() ?? start.add(const Duration(days: 364)),
      outcomes: s.yearlyGoal(units.length, hours),
      steps: [
        for (final (i, u) in units.indexed)
          PlanStep(
            label: s.hours(u.hours),
            title: '${s.n(u.number)}. ${r.nepali ? u.titleNe : u.title}',
            detail: [
              if (u.official) s.teachingWeeks(weeks[i]),
              u.parts.map(pick).join('; '),
            ].join('\n'),
          ),
      ],
      assessment: units.every((u) => u.official)
          ? pick((
              'आन्तरिक मूल्याङ्कन २५ प्रतिशत, अन्तिम लिखित परीक्षा ७५ प्रतिशत।',
              'Internal assessment 25%, final written exam 75%.'
            ))
          : pick((
              'हरेक पाठपछि छोटो प्रश्न, हरेक त्रैमासमा लिखित र प्रयोगात्मक मूल्याङ्कन।',
              'Short questions after each topic, with written and practical assessment every term.'
            )),
    );
  }

  final unit = units.firstWhere((u) => u.id == r.topicId);
  final l = _lessonFor(unit, r.part);
  final title = pick(l.title);
  final opener = pick(('सुरुवाती प्रश्न', 'Opening question'));
  final concept = pick(('मुख्य कुरा', 'Main idea'));
  final activity = pick(('क्रियाकलाप', 'Activity'));
  final example = pick(('उदाहरण र छलफल', 'Example and discussion'));
  final check = pick(('बुझाइ जाँच', 'Check understanding'));

  if (r.kind == PlanKind.weekly) {
    final week = [
      for (var i = 0; i < 7; i++) dayOf(r.startsOn).add(Duration(days: i)),
    ].where((d) => !weeklyHolidays.contains(d.weekday)).toList();
    // A week carries on through the parts of the unit. A single-part unit
    // spreads its one lesson over the week instead.
    final parts = unit.parts.skip(r.part).toList();
    final days = parts.length > 1
        ? [
            for (var i = 0; i < parts.length; i++)
              () {
                final lesson = _lessonFor(unit, r.part + i);
                return (pick(parts[i]), '${pick(lesson.concept)}\n${pick(lesson.activity)}');
              }(),
            (check, pick(l.questions)),
          ]
        : [
            ('$opener, $concept', '${pick(l.opener)}\n${pick(l.concept)}'),
            (activity, '${pick(l.activity)}\n${pick(l.observe)}'),
            (example, pick(l.example)),
            (
              pick(('समूह कार्य', 'Group work')),
              pick((
                'चार जनाको समूहमा घर वा गाउँबाट दुई नयाँ उदाहरण खोजेर प्रस्तुत गर्न लगाउनुहोस्।',
                'In groups of four, find two new examples from home or the village and present them.'
              ))
            ),
            (check, pick(l.questions)),
            (
              pick(('सुधार कक्षा', 'Extra help')),
              pick((
                'धेरैले बिराएका प्रश्न फेरि बुझाउनुहोस्।',
                'Explain again the questions that many students got wrong.'
              ))
            ),
          ];
    final count = week.length < days.length ? week.length : days.length;
    return plan(
      title: pick((unit.titleNe, unit.title)),
      endsOn: week.isEmpty ? dayOf(r.startsOn) : week[count - 1],
      outcomes: pick(l.outcome),
      materials: pick(l.materials),
      safety: pick(l.safety),
      steps: [
        for (var i = 0; i < count; i++)
          PlanStep(
              label: s.weekday(week[i].weekday), title: days[i].$1, detail: days[i].$2),
      ],
      assessment: pick(l.questions),
    );
  }

  // The two long parts get about a third each, rounded down to five minutes.
  final long = r.minutes ~/ 15 * 5;
  final last = r.minutes - 5 - 2 * long;
  PlanStep step(int minutes, String title, _Text detail) =>
      PlanStep(label: s.minutes(minutes), title: title, detail: pick(detail));

  final practical = r.kind == PlanKind.practical;
  return plan(
    title: title,
    endsOn: dayOf(r.startsOn),
    outcomes: pick(l.outcome),
    materials: pick(l.materials),
    safety: pick(l.safety),
    steps: practical
        ? [
            step(5, pick(('तयारी र सुरक्षा', 'Preparation and safety')), l.safety),
            step(long, pick(('प्रयोग', 'Experiment')), l.activity),
            step(long, pick(('अवलोकन', 'Observation')), l.observe),
            step(last, pick(('निष्कर्ष', 'Conclusion')), l.concept),
          ]
        : [
            step(5, opener, l.opener),
            step(long, activity, l.activity),
            step(long, concept, l.concept),
            step(last, check, l.example),
          ],
    assessment: pick(l.questions),
  );
}

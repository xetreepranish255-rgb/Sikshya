import '../core/bs_date.dart';
import '../core/strings.dart';
import 'curriculum.dart';
import 'models.dart';
import 'topic_notes.dart';

/// Hand-written sample lessons that stand in for the AI. They are ordinary
/// school science, not text from an official curriculum. Every other part of a
/// unit gets an outline from its topic note in [_outline].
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
    id: 'g8-science-7/3',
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

/// How a lesson of each subject usually runs. The topic note supplies the facts.
class _Way {
  const _Way({
    required this.materials,
    required this.activity,
    required this.observe,
    required this.safety,
  });

  final _Text materials;
  final _Text activity;
  final _Text observe;
  final _Text safety;
}

const _classSafety = (
  'समूह बनाउँदा बाटो खाली राख्नुहोस्। सबैलाई बोल्ने मौका दिनुहोस्, नजान्दा कसैलाई हाँस्न नदिनुहोस्।',
  'Keep the way clear when groups form. Let everyone speak, and let nobody laugh at a wrong answer.'
);

const _ways = {
  'science': _Way(
    materials: (
      'पाठ्यपुस्तक, पाटी, कापी र यो विषय देखाउने घर वा विद्यालयमै पाइने वस्तु वा चित्र।',
      'Textbook, board, exercise books, and things or pictures from home or school that show this topic.'
    ),
    activity: (
      'चार जनाको समूहमा वस्तु वा चित्र दिनुहोस्। पहिले अनुमान लेख्न, अनि हेरेर वा गरेर जाँच्न लगाउनुहोस्।',
      'Give groups of four a thing or picture. They write a guess first, then check it by looking or doing.'
    ),
    observe: (
      'के देखियो? अनुमान मिल्यो कि मिलेन? चित्रसहित कापीमा लेख्न लगाउनुहोस्।',
      'What did you see? Was the guess right? Write it with a drawing.'
    ),
    safety: (
      'शिक्षकले पहिले आफैँ गरेर हेर्नुहोस्। आगो, सिसा, बिजुली र रसायन विद्यार्थीलाई एक्लै चलाउन नदिनुहोस्।',
      'Try it yourself first. Never let students handle fire, glass, mains electricity or chemicals alone.'
    ),
  ),
  'mathematics': _Way(
    materials: (
      'पाठ्यपुस्तक, पाटी, कापी, रुलर। ज्यामितिका लागि ज्यामिति बाकस, गन्नका लागि सिन्का वा ढुङ्गा।',
      'Textbook, board, exercise books, ruler. A geometry box for shapes, sticks or stones for counting.'
    ),
    activity: (
      'पाटीमा एउटा उदाहरण चरण चरण गर्नुहोस्। दोस्रो उदाहरण सबैसँग सोधेर गर्नुहोस्। अनि जोडीमा तीन प्रश्न गराउनुहोस्।',
      'Work one example step by step on the board. Do a second by asking the class. Then pairs solve three.'
    ),
    observe: (
      'जोडीले एकअर्काको हिसाब जाँचून्। फरक उत्तर आए कुन चरणमा फरक पर्‍यो खोजून्।',
      'Pairs check each other. If answers differ, find the step where they parted.'
    ),
    safety: (
      'कम्पास र डिभाइडरको टुप्पो कसैतिर नफर्काउनुहोस्। काम सकिएपछि बाकसमा राख्नुहोस्।',
      'Never point a compass or divider at anyone. Put them back in the box after use.'
    ),
  ),
  'social': _Way(
    materials: (
      'पाठ्यपुस्तक, नक्सा वा चित्र, पुरानो पत्रिका, चार्ट पेपर र कलम।',
      'Textbook, a map or pictures, old newspapers, chart paper and pens.'
    ),
    activity: (
      'समूहमा आफ्नो गाउँ वा सहरको एउटा उदाहरण छान्न, छलफल गर्न र चार्टमा तीन बुँदा लेख्न लगाउनुहोस्।',
      'Each group picks an example from its own village or town, discusses it and writes three points on a chart.'
    ),
    observe: (
      'हरेक समूहले प्रस्तुत गरोस्। अरूले एउटा प्रश्न सोधून् र एउटा राम्रो कुरा भनून्।',
      'Each group presents. The others ask one question and name one good thing.'
    ),
    safety: (
      'जात, धर्म, परिवार वा आम्दानीका आधारमा कसैलाई होच्याउने कुरा हुन नदिनुहोस्। बाहिर जाँदा शिक्षक साथमा हुनुहोस्।',
      'Allow nothing that shames anyone for caste, religion, family or income. A teacher goes along on visits.'
    ),
  ),
  'health': _Way(
    materials: (
      'पाठ्यपुस्तक, चार्ट। खेलका लागि बल र चुना, कलाका लागि कागज र रङ, सङ्गीतका लागि मादल वा ताली।',
      'Textbook and charts. Balls and line markers for games, paper and colours for art, a madal or clapping for music.'
    ),
    activity: (
      'शिक्षकले पहिले गरेर देखाउनुहोस्। विद्यार्थीले बिस्तारै दोहोर्‍याऊन्, अनि जोडी वा समूहमा अभ्यास गरून्।',
      'Show it first. Students copy it slowly, then practise in pairs or groups.'
    ),
    observe: (
      'के सजिलो र के गाह्रो भयो? साथीको राम्रो सिप एउटा भन्न लगाउनुहोस्।',
      'What was easy and what was hard? Each names one thing a friend did well.'
    ),
    safety: (
      'खेल र योगअघि शरीर तताउनुहोस्, ठाउँ सफा र समथर राख्नुहोस्। बिरामी वा दुखेको विद्यार्थीलाई कर नगर्नुहोस्। निजी प्रश्न गोप्य राख्नुहोस्।',
      'Warm up before games and yoga on clean, flat ground. Never force a student who is ill or hurt. Keep private questions private.'
    ),
  ),
};

const _reading = _Way(
  materials: ('पाठ्यपुस्तक, पाटी, नयाँ शब्दका पत्ती।', 'Textbook, board, cards with the new words.'),
  activity: (
    'शीर्षक र चित्र हेरेर अनुमान गराउनुहोस्। शिक्षकले एक पटक पढ्ने, विद्यार्थीले मौन पढ्ने, अनि जोडीमा पालैपालो पढ्ने।',
    'Guess from the title and picture. Read aloud once, then students read silently, then in turns in pairs.'
  ),
  observe: (
    'पाँच नयाँ शब्दको अर्थ वाक्यबाट खोज्न र तीन प्रश्नको उत्तर दिन लगाउनुहोस्।',
    'Find the meaning of five new words from the sentences and answer three questions.'
  ),
  safety: _classSafety,
);
const _language = _Way(
  materials: ('पाठ्यपुस्तक, पाटी, वाक्य लेखिएका पत्ती।', 'Textbook, board, sentence cards.'),
  activity: (
    'पाठबाट तीन उदाहरण पाटीमा लेख्नुहोस्। नियम विद्यार्थीलाई नै खोज्न लगाउनुहोस्, अनि जोडीमा पाँच नयाँ उदाहरण बनाउन लगाउनुहोस्।',
    'Write three examples from the lesson on the board. Let students find the rule, then pairs make five new examples.'
  ),
  observe: (
    'साथीको कापी साटेर जाँचून्। धेरैले बिराएको एउटा उदाहरण पाटीमा सच्याउनुहोस्।',
    'Swap books and check. Correct on the board one example that many got wrong.'
  ),
  safety: _classSafety,
);
const _speaking = _Way(
  materials: ('संवाद लेखिएको चार्ट, भूमिका पत्ती।', 'A chart with a short dialogue, role cards.'),
  activity: (
    'छोटो संवाद दुई पटक सुनाउनुहोस्। सबैले दोहोर्‍याऊन्, अनि जोडीमा नाम र ठाउँ बदलेर बोलून्।',
    'Say a short dialogue twice. All repeat, then pairs speak it with new names and places.'
  ),
  observe: (
    'तीन जोडीले अगाडि आएर बोलून्। अरूले प्रयोग भएको मुख्य वाक्य टिपून्।',
    'Three pairs perform. The others note the key sentence they heard.'
  ),
  safety: _classSafety,
);
const _writing = _Way(
  materials: ('कापी, कलम, नमुना लेख।', 'Exercise books, pens, a model text.'),
  activity: (
    'नमुना हेरेर बुँदा टिप्ने, पहिलो मस्यौदा लेख्ने, साथीलाई पढ्न दिने र सच्याएर सार्ने चारै चरण गराउनुहोस्।',
    'Use all four steps: note points from a model, write a first draft, let a friend read it, then correct and copy.'
  ),
  observe: (
    'साथीको लेखमा एउटा राम्रो कुरा र एउटा सुझाव लेखून्। दुई जनाको लेख पढेर सुनाउनुहोस्।',
    'Write one good thing and one suggestion on a friend\'s text. Read two texts aloud.'
  ),
  safety: _classSafety,
);

/// Unit ids look like g5-science-1.
_Way _wayOf(CurriculumTopic unit, int part) => switch (unit.id.split('-')[1]) {
      'nepali' => const [_reading, _language, _language, _writing][part],
      'english' => const [_reading, _speaking, _language, _writing][part],
      final subject => _ways[subject]!,
    };

/// An outline from the topic note, which says what to explain, and the usual way
/// of teaching the subject. Parts of a language unit without a note leave the
/// main idea to the textbook.
_Lesson _outline(CurriculumTopic unit, _Text part, String id) {
  final (ne, en) = part;
  final index = unit.parts.indexOf(part);
  final way = _wayOf(unit, index);
  final note = topicNotes[unit.id]?[index];
  final own = note?.activity;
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
    concept: note?.explain ??
        (
          'पाठ्यपुस्तकको पाठबाट "$ne" का उदाहरण देखाएर बुझाउनुहोस्। आफ्ना बुँदा यहाँ थप्नुहोस्।',
          'Explain "$en" with examples from the lesson in the textbook. Add your own points here.'
        ),
    materials: way.materials,
    activity: own == null
        ? way.activity
        : ('${own.$1}\n${way.activity.$1}', '${own.$2}\n${way.activity.$2}'),
    observe: way.observe,
    safety: way.safety,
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

  final units = curriculumFor(r.taughtClass.grade, r.taughtClass.subject);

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
              s.teachingWeeks(weeks[i]),
              u.parts.map(pick).join('; '),
            ].join('\n'),
          ),
      ],
      assessment: r.taughtClass.grade > 8
          ? pick((
              'आन्तरिक मूल्याङ्कन २५ प्रतिशत, अन्तिम लिखित परीक्षा ७५ प्रतिशत।',
              'Internal assessment 25%, final written exam 75%.'
            ))
          : pick((
              'आन्तरिक मूल्याङ्कन ५० प्रतिशत, अन्तिम परीक्षा ५० प्रतिशत।',
              'Internal assessment 50%, final exam 50%.'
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

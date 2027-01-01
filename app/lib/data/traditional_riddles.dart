/// Old गाउँखाने कथा that people have passed on by word of mouth. Each was found
/// in at least two separate published places with the same answer. Spelling is
/// made regular; the English and the explanations were written for this app.
/// Each is (riddle, answer, explanation) in (Nepali, English).
const traditionalRiddles = <((String, String), (String, String), (String, String))>[
  (
    ('नौतले घरको न झ्याल न ढोका। के हो?', 'A house of nine floors with no window and no door. What is it?'),
    ('बाँस', 'Bamboo'),
    ('बाँसका आँख्ला घरका तलाजस्ता देखिन्छन्।', 'The joints of bamboo look like the floors of a house.')
  ),
  (
    (
      'धार्नी न बिसौली, दुई हातले उचाली। के हो?',
      'Not heavy at all, yet lifted with two hands. What is it?'
    ),
    ('टोपी', 'A topi (cap)'),
    (
      'धार्नी र बिसौली तौलका पुराना नाप हुन्। टोपी हलुका हुन्छ, तर दुई हातले लगाइन्छ।',
      'Dharni and bisauli are old weights. A cap is light, but you put it on with two hands.'
    )
  ),
  (
    (
      'सेती गाई पानी खान गई, फर्केर आउँदा राती भई। के हो?',
      'A white cow went to drink and came back red. What is it?'
    ),
    ('सेलरोटी पकाएको', 'Cooking sel roti'),
    (
      'सेतो पिठो तातो तेलमा हालेपछि रातो रोटी भएर निस्कन्छ।',
      'White batter goes into hot oil and comes out as a red-brown roti.'
    )
  ),
  (
    ('आमा छाद्छे, छोरी खान्छे। के हो?', 'The mother pours out and the daughter drinks. What is it?'),
    ('गाग्रीबाट लोटामा पानी सारेको', 'Pouring water from a gagri into a lota'),
    ('ठुलो गाग्री आमा हो, सानो लोटा छोरी हो।', 'The big water pot is the mother, and the small one is the daughter.')
  ),
  (
    ('तीन भाइको एउटै पगरी। के हो?', 'Three brothers wear one turban. What is it?'),
    ('ओदान', 'An odan (cooking stand)'),
    (
      'चुलोमा भाँडो राख्ने ओदानका तीन खुट्टालाई एउटै गोलो फलामले जोड्छ।',
      'Three legs are joined by one iron ring. The pot sits on it over the fire.'
    )
  ),
  (
    (
      'खाऊँ रोटी खाइनसक्नु, दाऊँ बहर दाइँनसक्नु, टेकौँ लौरो टेकिनसक्नु। के के हुन्?',
      'A roti nobody can eat, a bull nobody can yoke, a stick nobody can lean on. What are they?'
    ),
    ('घाम, बाघ र सर्प', 'The sun, a tiger and a snake'),
    (
      'घाम रोटीजस्तो गोलो, बाघ गोरुजत्रो र सर्प लौरोजस्तो लामो हुन्छ।',
      'The sun is round like a roti, a tiger is as big as a bull, and a snake is long like a stick.'
    )
  ),
  (
    ('अग्लो पहरामा गुराँस फुलेको। के हो?', 'A rhododendron in flower on a high cliff. What is it?'),
    ('निधारको टीका', 'The tika on a forehead'),
    ('निधार पहरा हो, रातो टीका गुराँस हो।', 'The forehead is the cliff, and the red tika is the flower.')
  ),
  (
    ('अँध्यारो ओडारमा सेता जन्ती। के हुन्?', 'White wedding guests in a dark cave. What are they?'),
    ('दाँत', 'Teeth'),
    ('मुख ओडार हो, लाइनमा बसेका दाँत जन्ती हुन्।', 'The mouth is the cave, and the teeth are guests in a row.')
  ),
  (
    ('लिखितिखी लिखितिखी, आमाभन्दा छोरी तिखी। के हो?', 'The daughter is sharper than her mother. What is it?'),
    ('जिरे खुर्सानी', 'The small jire chilli'),
    ('सानो जिरे खुर्सानी धेरै पिरो हुन्छ।', 'This chilli is very small but very hot.')
  ),
  (
    ('उँधोबाट हाँस आयो, एक मुठी घाँस ल्यायो। के हो?', 'A duck came up from below with a handful of grass. What is it?'),
    ('मुला', 'A white radish'),
    ('सेतो मुला हाँस हो, माथिको हरियो पात घाँस हो।', 'The white radish is the duck, and its green leaves are the grass.')
  ),
  (
    ('न हाँगा न पात, जतिसुकै काटे पनि पलाउने जात। के हुन्?', 'No branch and no leaf, but it grows again however often you cut it. What are they?'),
    ('नङ र कपाल', 'Nails and hair'),
    ('नङ र कपाल काटे पनि फेरि बढ्छन्।', 'Nails and hair keep growing after you cut them.')
  ),
  (
    ('तामे नली, फलामे फली। के हो?', 'A copper pipe that bears iron fruit. What is it?'),
    ('फापर', 'Buckwheat'),
    ('फापरको डाँठ तामाजस्तो रातो र दाना फलामजस्तो कालो हुन्छ।', 'Buckwheat has a copper-red stem and iron-black grains.')
  ),
  (
    ('एउटा ठुटामा दुइटा च्याउ। के हुन्?', 'Two mushrooms on one tree stump. What are they?'),
    ('कान', 'Ears'),
    ('टाउको ठुटा हो, दुई कान च्याउ हुन्।', 'The head is the stump, and the two ears are the mushrooms.')
  ),
  (
    ('अँध्यारो कुनामा काली बूढी। के हो?', 'A black old woman in a dark corner. What is it?'),
    ('हाँडी', 'A clay cooking pot'),
    ('हाँडी चुलोको धुवाँले कालो हुन्छ।', 'The smoke of the fire makes the pot black.')
  ),
  (
    ('एकसिङे गाई, जति खुवायो उति खाई। के हो?', 'A cow with one horn that eats as much as you feed it. What is it?'),
    ('जाँतो', 'A janto (grinding stone)'),
    (
      'जाँतो घुमाउने हातो सिङ हो। अन्न हालेको हाल्यै पिस्छ।',
      'The handle of the stone is the horn. It keeps grinding the grain you put in.'
    )
  ),
  (
    ('जुँगा तान्दा मुख बाउँछ। के हो?', 'Pull its moustache and it opens its mouth. What is it?'),
    ('थैली', 'A cloth purse'),
    ('डोरी जुँगा हो। डोरी तान्दा थैलीको मुख खुल्छ।', 'The strings are the moustache. Pull them and the purse opens.')
  ),
];

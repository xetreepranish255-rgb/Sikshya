/// Element in Nepali and English|symbol|atomic number.
const gkElements = '''
हाइड्रोजन|Hydrogen|H|1
हिलियम|Helium|He|2
लिथियम|Lithium|Li|3
बेरिलियम|Beryllium|Be|4
बोरोन|Boron|B|5
कार्बन|Carbon|C|6
नाइट्रोजन|Nitrogen|N|7
अक्सिजन|Oxygen|O|8
फ्लोरिन|Fluorine|F|9
नियोन|Neon|Ne|10
सोडियम|Sodium|Na|11
म्याग्नेसियम|Magnesium|Mg|12
एल्युमिनियम|Aluminium|Al|13
सिलिकन|Silicon|Si|14
फस्फोरस|Phosphorus|P|15
सल्फर|Sulphur|S|16
क्लोरिन|Chlorine|Cl|17
आर्गन|Argon|Ar|18
पोटासियम|Potassium|K|19
क्याल्सियम|Calcium|Ca|20
क्रोमियम|Chromium|Cr|-
म्याङ्गनिज|Manganese|Mn|-
फलाम|Iron|Fe|-
कोबाल्ट|Cobalt|Co|-
निकेल|Nickel|Ni|-
तामा|Copper|Cu|-
जस्ता|Zinc|Zn|-
चाँदी|Silver|Ag|-
टिन|Tin|Sn|-
आयोडिन|Iodine|I|-
सुन|Gold|Au|-
पारो|Mercury|Hg|-
सिसा|Lead|Pb|-
युरेनियम|Uranium|U|-
''';

/// Lists of subject|subject|answer|answer, in Nepali and English, behind one
/// question. The wrong answers come from the other rows.
typedef GkList = ({(String, String) question, String rows});

const gkScienceLists = <GkList>[
  (
    question: ('{0} केको अध्ययन हो?', 'What does {0} study?'),
    rows: '''
वनस्पतिशास्त्र|botany|बिरुवा|Plants
प्राणीशास्त्र|zoology|जनावर|Animals
खगोलशास्त्र|astronomy|तारा र ग्रह|Stars and planets
भूगर्भशास्त्र|geology|पृथ्वीका चट्टान|Rocks of the Earth
मौसम विज्ञान|meteorology|मौसम|Weather
पुरातत्त्व|archaeology|पुराना वस्तु र अवशेष|Remains of the past
कीटविज्ञान|entomology|किरा|Insects
पन्छीविज्ञान|ornithology|चरा|Birds
हृदय रोग विज्ञान|cardiology|मुटु|The heart
जीवाणु विज्ञान|bacteriology|ब्याक्टेरिया|Bacteria
आनुवंशिक विज्ञान|genetics|आमाबुबाबाट सन्तानमा सर्ने गुण|How features pass from parents to children
पारिस्थितिक विज्ञान|ecology|जीव र वातावरणको सम्बन्ध|Living things and their surroundings
भूकम्प विज्ञान|seismology|भूकम्प|Earthquakes
जीवावशेष विज्ञान|palaeontology|जीवका पुराना अवशेष (फसिल)|Fossils
मनोविज्ञान|psychology|मन र व्यवहार|Mind and behaviour
शरीर रचना विज्ञान|anatomy|शरीरको बनोट|The structure of the body
'''
  ),
  (
    question: ('{0}ले के नाप्छ?', 'What does {0} measure?'),
    rows: '''
थर्मोमिटर|a thermometer|तापक्रम|Temperature
ब्यारोमिटर|a barometer|हावाको चाप|Air pressure
हाइग्रोमिटर|a hygrometer|हावामा भएको आर्द्रता|Humidity
एनिमोमिटर|an anemometer|हावाको गति|Wind speed
स्पिडोमिटर|a speedometer|गाडीको गति|Speed of a vehicle
ओडोमिटर|an odometer|गाडीले पार गरेको दूरी|Distance a vehicle has travelled
एमिटर|an ammeter|विद्युत् धारा|Electric current
भोल्टमिटर|a voltmeter|भोल्टेज|Voltage
सिस्मोग्राफ|a seismograph|भूकम्पको कम्पन|Shaking of an earthquake
ल्याक्टोमिटर|a lactometer|दुधको शुद्धता|Purity of milk
वर्षामापक|a rain gauge|वर्षाको मात्रा|Amount of rain
भौतिक तराजु|a beam balance|पिण्ड|Mass
स्प्रिङ तराजु|a spring balance|तौल|Weight
घडी|a clock|समय|Time
अल्टिमिटर|an altimeter|उचाइ|Height above sea level
रक्तचाप नाप्ने यन्त्र|a sphygmomanometer|रक्तचाप|Blood pressure
'''
  ),
  (
    question: ('{0}को एसआई (SI) एकाइ के हो?', 'What is the SI unit of {0}?'),
    rows: '''
लम्बाइ|length|मिटर|Metre
पिण्ड|mass|किलोग्राम|Kilogram
समय|time|सेकेन्ड|Second
विद्युत् धारा|electric current|एम्पियर|Ampere
तापक्रम|temperature|केल्भिन|Kelvin
बल|force|न्युटन|Newton
कार्य र ऊर्जा|work and energy|जुल|Joule
शक्ति|power|वाट|Watt
चाप|pressure|पास्कल|Pascal
विद्युत् अवरोध|electrical resistance|ओम|Ohm
आवृत्ति|frequency|हर्ज|Hertz
भोल्टेज|voltage|भोल्ट|Volt
'''
  ),
  (
    question: ('{0} कुन समूहको जीव हो?', 'Which group does {0} belong to?'),
    rows: '''
चमेरो|the bat|स्तनधारी|Mammals
ह्वेल|the whale|स्तनधारी|Mammals
डल्फिन|the dolphin|स्तनधारी|Mammals
हात्ती|the elephant|स्तनधारी|Mammals
मुसा|the mouse|स्तनधारी|Mammals
कङ्गारु|the kangaroo|स्तनधारी|Mammals
गैँडा|the rhinoceros|स्तनधारी|Mammals
मानिस|the human|स्तनधारी|Mammals
पेन्गुइन|the penguin|चरा|Birds
अस्ट्रिच|the ostrich|चरा|Birds
डाँफे|the danphe|चरा|Birds
लाटोकोसेरो|the owl|चरा|Birds
हाँस|the duck|चरा|Birds
गिद्ध|the vulture|चरा|Birds
सर्प|the snake|सरीसृप|Reptiles
छेपारो|the lizard|सरीसृप|Reptiles
गोही|the crocodile|सरीसृप|Reptiles
कछुवा|the turtle|सरीसृप|Reptiles
अजिङ्गर|the python|सरीसृप|Reptiles
भ्यागुतो|the frog|उभयचर|Amphibians
सलामान्डर|the salamander|उभयचर|Amphibians
टोड|the toad|उभयचर|Amphibians
सार्क|the shark|माछा|Fish
रोहु|the rohu|माछा|Fish
असला|the asala (snow trout)|माछा|Fish
समुद्री घोडा|the seahorse|माछा|Fish
मौरी|the bee|किरा|Insects
पुतली|the butterfly|किरा|Insects
कमिला|the ant|किरा|Insects
लामखुट्टे|the mosquito|किरा|Insects
झिँगा|the housefly|किरा|Insects
फट्याङ्ग्रो|the grasshopper|किरा|Insects
'''
  ),
  (
    question: ('{0}को आविष्कार वा खोजसँग कसको नाम जोडिएको छ?', 'Whose name is linked with {0}?'),
    rows: '''
टेलिफोन|the telephone|अलेक्जेन्डर ग्राहम बेल|Alexander Graham Bell
हवाईजहाज|the aeroplane|राइट दाजुभाइ|The Wright brothers
सापेक्षताको सिद्धान्त|the theory of relativity|अल्बर्ट आइन्स्टाइन|Albert Einstein
प्राकृतिक छनोटको सिद्धान्त|the theory of natural selection|चार्ल्स डार्विन|Charles Darwin
रेडियम|radium|मेरी र पियरे क्युरी|Marie and Pierre Curie
एक्स-रे|X-rays|विल्हेम रोन्टगेन|Wilhelm Röntgen
बिफरको खोप|the smallpox vaccine|एडवार्ड जेनर|Edward Jenner
रेबिजको खोप|the rabies vaccine|लुई पास्चर|Louis Pasteur
डाइनामाइट|dynamite|अल्फ्रेड नोबेल|Alfred Nobel
विश्वव्यापी वेब (WWW)|the World Wide Web|टिम बर्नर्स-ली|Tim Berners-Lee
तत्त्वको आवर्त तालिका|the periodic table|दिमित्री मेन्डेलिभ|Dmitri Mendeleev
आनुवंशिकताका नियम|the laws of heredity|ग्रेगर मेन्डेल|Gregor Mendel
विद्युत् चुम्बकीय प्रेरण|electromagnetic induction|माइकल फाराडे|Michael Faraday
इलेक्ट्रोन|the electron|जे. जे. थम्सन|J. J. Thomson
दृष्टिविहीनले छामेर पढ्ने लिपि|writing that blind people read by touch|लुई ब्रेल|Louis Braille
उत्प्लावनको सिद्धान्त|the principle of buoyancy|आर्किमिडिज|Archimedes
'''
  ),
  (
    question: ('{0}को बच्चालाई अङ्ग्रेजीमा के भनिन्छ?', 'What is the young of {0} called?'),
    rows: '''
गाई|a cow|Calf|Calf
कुकुर|a dog|Puppy|Puppy
बिरालो|a cat|Kitten|Kitten
भेडा|a sheep|Lamb|Lamb
बाख्रा|a goat|Kid|Kid
घोडा|a horse|Foal|Foal
सिंह|a lion|Cub|Cub
हाँस|a duck|Duckling|Duckling
भ्यागुतो|a frog|Tadpole|Tadpole
कुखुरा|a hen|Chick|Chick
कङ्गारु|a kangaroo|Joey|Joey
'''
  ),
  (
    question: ('{0}बाट बनेको ऊर्जा कस्तो ऊर्जा हो?', 'What kind of energy source is {0}?'),
    rows: '''
घाम|sunlight|नवीकरणीय|Renewable
हावा|wind|नवीकरणीय|Renewable
बगेको पानी|flowing water|नवीकरणीय|Renewable
गोबर ग्यास|biogas|नवीकरणीय|Renewable
कोइला|coal|अनवीकरणीय|Non-renewable
पेट्रोल|petrol|अनवीकरणीय|Non-renewable
डिजेल|diesel|अनवीकरणीय|Non-renewable
प्राकृतिक ग्यास|natural gas|अनवीकरणीय|Non-renewable
'''
  ),
];

/// Single questions: question|question|then four answers, each in Nepali and
/// English, the right one first.
const gkScienceSingles = '''
सूर्य के हो?|What is the Sun?|तारा|A star|ग्रह|A planet|उपग्रह|A moon|पुच्छ्रेतारा|A comet
चन्द्रमा पृथ्वीको के हो?|What is the Moon to the Earth?|प्राकृतिक उपग्रह|Its natural satellite|ग्रह|A planet|तारा|A star|कृत्रिम उपग्रह|An artificial satellite
सौर्यमण्डलमा कति ओटा ग्रह छन्?|How many planets are in the solar system?|८|8|७|7|९|9|१२|12
सूर्यबाट पृथ्वीसम्म प्रकाश आइपुग्न करिब कति समय लाग्छ?|About how long does sunlight take to reach the Earth?|८ मिनेट|8 minutes|८ सेकेन्ड|8 seconds|८ घण्टा|8 hours|८ दिन|8 days
पृथ्वीले सूर्यलाई एक पटक घुम्न करिब कति दिन लाग्छ?|About how many days does the Earth take to go round the Sun?|३६५|365|३०|30|२४|24|१००|100
दिन र रात किन हुन्छ?|Why do we have day and night?|पृथ्वी आफ्नै अक्षमा घुम्ने भएकाले|Because the Earth spins|सूर्य घुम्ने भएकाले|Because the Sun goes round us|चन्द्रमाले सूर्य छेक्ने भएकाले|Because the Moon hides the Sun|बादल लाग्ने भएकाले|Because of clouds
पृथ्वी सूर्य र चन्द्रमाको बीचमा पर्दा के हुन्छ?|What happens when the Earth comes between the Sun and the Moon?|चन्द्रग्रहण|A lunar eclipse|सूर्यग्रहण|A solar eclipse|भूकम्प|An earthquake|वर्षा|Rain
वायुमण्डलमा सबैभन्दा धेरै हुने ग्यास कुन हो?|Which gas is most common in the air?|नाइट्रोजन|Nitrogen|अक्सिजन|Oxygen|कार्बन डाइअक्साइड|Carbon dioxide|आर्गन|Argon
बरफ पग्लेर पानी हुनु कस्तो परिवर्तन हो?|What kind of change is ice melting into water?|भौतिक परिवर्तन|A physical change|रासायनिक परिवर्तन|A chemical change|जैविक परिवर्तन|A biological change|कुनै परिवर्तन होइन|No change at all
फलाममा खिया लाग्न के के चाहिन्छ?|What does iron need to rust?|हावा र पानी|Air and water|घाम मात्र|Only sunlight|तेल|Oil|चिसो मात्र|Only cold
पानी वाष्प भएर उड्ने क्रियालाई के भनिन्छ?|What is it called when water turns into vapour?|वाष्पीकरण|Evaporation|सङ्घनन|Condensation|जम्नु|Freezing|पग्लनु|Melting
बिरुवाको कुन भागले जमिनबाट पानी लिन्छ?|Which part of a plant takes water from the soil?|जरा|Root|पात|Leaf|फूल|Flower|फल|Fruit
पातलाई हरियो बनाउने पदार्थ कुन हो?|What makes leaves green?|क्लोरोफिल|Chlorophyll|हेमोग्लोबिन|Haemoglobin|मेलानिन|Melanin|क्याल्सियम|Calcium
ध्वनि कुन ठाउँमा हिँड्न सक्दैन?|Where can sound not travel?|शून्य (निर्वात) मा|In a vacuum|पानीमा|In water|हावामा|In air|फलाममा|In iron
चुम्बकले यीमध्ये कुनलाई तान्छ?|Which of these does a magnet attract?|फलामको किला|An iron nail|काठको सिन्का|A wooden stick|प्लास्टिकको कलम|A plastic pen|कागज|Paper
सेतो प्रकाश प्रिज्मबाट जाँदा कति रङमा छुट्टिन्छ?|Into how many colours does a prism split white light?|७|7|३|3|५|5|१०|10
सबैभन्दा छिटो दौडने जमिनको जनावर कुन हो?|Which land animal runs fastest?|चिता|The cheetah|हात्ती|The elephant|गाई|The cow|कछुवा|The turtle
संसारको सबैभन्दा ठुलो जनावर कुन हो?|Which is the largest animal in the world?|नीलो ह्वेल|The blue whale|अफ्रिकी हात्ती|The African elephant|जिराफ|The giraffe|सार्क|The shark
माकुरोका कति खुट्टा हुन्छन्?|How many legs does a spider have?|८|8|६|6|४|4|१०|10
किराका कति खुट्टा हुन्छन्?|How many legs does an insect have?|६|6|८|8|४|4|१००|100
माछाले केबाट सास फेर्छ?|What do fish breathe with?|फुल्का|Gills|फोक्सो|Lungs|छाला मात्र|Only the skin|पखेटा|Fins
ऊर्जा बचत गर्ने बत्ती कुन हो?|Which lamp saves the most energy?|एलईडी बत्ती|LED lamp|फिलामेन्ट बत्ती|Filament bulb|मैनबत्ती|Candle|मट्टीतेलको टुकी|Kerosene lamp
बिजुलीको तार यीमध्ये केबाट बनाइन्छ?|What are electric wires made of?|तामा|Copper|रबर|Rubber|काठ|Wood|सिसा (काँच)|Glass
अम्लले निलो लिटमस कागजलाई कुन रङ बनाउँछ?|What colour does an acid turn blue litmus paper?|रातो|Red|हरियो|Green|पहेँलो|Yellow|सेतो|White
कागतीमा कुन अम्ल हुन्छ?|Which acid is in lemons?|साइट्रिक अम्ल|Citric acid|हाइड्रोक्लोरिक अम्ल|Hydrochloric acid|सल्फ्युरिक अम्ल|Sulphuric acid|ल्याक्टिक अम्ल|Lactic acid
कम्प्युटरको "दिमाग" कुनलाई भनिन्छ?|Which part is called the "brain" of a computer?|सीपीयू|CPU|माउस|Mouse|मोनिटर|Monitor|प्रिन्टर|Printer
''';

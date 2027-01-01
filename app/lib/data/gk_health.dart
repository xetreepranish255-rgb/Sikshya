import 'gk_science.dart';

/// The written questions in general_knowledge.dart that are about health.
const gkHealthFacts = {
  'How many bones does an adult human have?',
  'Which organ pumps blood around the body?',
  'Which is the largest organ of the body?',
  'How does malaria spread?',
  'Which vitamin does the skin make with the help of sunlight?',
  'Who discovered penicillin?',
};

/// What people learn at school. It is not advice for someone who is ill.
const gkHealthLists = <GkList>[
  (
    question: ('{0} केका कारण लाग्छ?', 'What causes {0}?'),
    rows: '''
रुघा|the common cold|भाइरस|A virus
इन्फ्लुएन्जा|influenza|भाइरस|A virus
दादुरा|measles|भाइरस|A virus
रुबेला|rubella|भाइरस|A virus
हाँडे|mumps|भाइरस|A virus
ठेउला|chickenpox|भाइरस|A virus
पोलियो|polio|भाइरस|A virus
रेबिज|rabies|भाइरस|A virus
डेङ्गु|dengue|भाइरस|A virus
कोभिड-१९|COVID-19|भाइरस|A virus
जापानी इन्सेफलाइटिस|Japanese encephalitis|भाइरस|A virus
क्षयरोग|tuberculosis|ब्याक्टेरिया|Bacteria
हैजा|cholera|ब्याक्टेरिया|Bacteria
टाइफाइड|typhoid|ब्याक्टेरिया|Bacteria
धनुष्टङ्कार|tetanus|ब्याक्टेरिया|Bacteria
कुष्ठरोग|leprosy|ब्याक्टेरिया|Bacteria
भ्यागुते रोग|diphtheria|ब्याक्टेरिया|Bacteria
लहरे खोकी|whooping cough|ब्याक्टेरिया|Bacteria
स्क्रब टाइफस|scrub typhus|ब्याक्टेरिया|Bacteria
औलो|malaria|परजीवी|A parasite
कालाजार|kala-azar|परजीवी|A parasite
हात्तीपाइले|lymphatic filariasis|परजीवी|A parasite
लुतो|scabies|परजीवी|A parasite
अङ्कुसे जुका|hookworm infection|परजीवी|A parasite
दाद|ringworm|ढुसी|A fungus
खुट्टाको औँलाबीचको ढुसी रोग|athlete's foot|ढुसी|A fungus
स्कर्भी|scurvy|पोषणको कमी|Lack of a nutrient
रिकेट्स|rickets|पोषणको कमी|Lack of a nutrient
बेरीबेरी|beriberi|पोषणको कमी|Lack of a nutrient
'''
  ),
  (
    question: ('{0} मुख्य रूपमा कसरी सर्छ?', 'How does {0} mainly spread?'),
    rows: '''
डेङ्गु|dengue|लामखुट्टेको टोकाइ|Mosquito bites
जापानी इन्सेफलाइटिस|Japanese encephalitis|लामखुट्टेको टोकाइ|Mosquito bites
हात्तीपाइले|lymphatic filariasis|लामखुट्टेको टोकाइ|Mosquito bites
हैजा|cholera|दूषित पानी र खाना|Dirty water and food
टाइफाइड|typhoid|दूषित पानी र खाना|Dirty water and food
हेपाटाइटिस ए|hepatitis A|दूषित पानी र खाना|Dirty water and food
क्षयरोग|tuberculosis|खोकी र हाछ्युँबाट हावामा|Through the air, by coughing and sneezing
दादुरा|measles|खोकी र हाछ्युँबाट हावामा|Through the air, by coughing and sneezing
इन्फ्लुएन्जा|influenza|खोकी र हाछ्युँबाट हावामा|Through the air, by coughing and sneezing
लहरे खोकी|whooping cough|खोकी र हाछ्युँबाट हावामा|Through the air, by coughing and sneezing
रेबिज|rabies|रोग लागेको जनावरको टोकाइ|The bite of an infected animal
कालाजार|kala-azar|भुसुनाको टोकाइ|Sandfly bites
स्क्रब टाइफस|scrub typhus|सानो किर्नाजस्तो माइटको टोकाइ|Bites of tiny mites
'''
  ),
  (
    question: ('{0}बाट हामीलाई मुख्य रूपमा के मिल्छ?', 'What do we mainly get from {0}?'),
    rows: '''
भात|rice|कार्बोहाइड्रेट|Carbohydrate
रोटी|bread|कार्बोहाइड्रेट|Carbohydrate
मकै|maize|कार्बोहाइड्रेट|Carbohydrate
आलु|potato|कार्बोहाइड्रेट|Carbohydrate
कोदोको ढिँडो|millet dhindo|कार्बोहाइड्रेट|Carbohydrate
चिउरा|beaten rice|कार्बोहाइड्रेट|Carbohydrate
सखरखण्ड|sweet potato|कार्बोहाइड्रेट|Carbohydrate
चिनी|sugar|कार्बोहाइड्रेट|Carbohydrate
माछा|fish|प्रोटिन|Protein
कुखुराको मासु|chicken|प्रोटिन|Protein
अण्डाको सेतो भाग|egg white|प्रोटिन|Protein
दाल|lentils|प्रोटिन|Protein
भटमास|soybeans|प्रोटिन|Protein
चना|chickpeas|प्रोटिन|Protein
सिमी|beans|प्रोटिन|Protein
घिउ|ghee|चिल्लो पदार्थ|Fat
तोरीको तेल|mustard oil|चिल्लो पदार्थ|Fat
नौनी|butter|चिल्लो पदार्थ|Fat
सूर्यमुखीको तेल|sunflower oil|चिल्लो पदार्थ|Fat
पालुङ्गो|spinach|भिटामिन र खनिज|Vitamins and minerals
गाजर|carrot|भिटामिन र खनिज|Vitamins and minerals
सुन्तला|orange|भिटामिन र खनिज|Vitamins and minerals
अम्बा|guava|भिटामिन र खनिज|Vitamins and minerals
अमला|amla|भिटामिन र खनिज|Vitamins and minerals
गोलभेँडा|tomato|भिटामिन र खनिज|Vitamins and minerals
मेवा|papaya|भिटामिन र खनिज|Vitamins and minerals
'''
  ),
  (
    question: ('{0}ले मुख्य रूपमा के काम गर्छ?', 'What is the main work of the {0}?'),
    rows: '''
फोक्सो|lungs|अक्सिजन लिने र कार्बन डाइअक्साइड फाल्ने|Take in oxygen and give out carbon dioxide
मृगौला|kidneys|रगत छानेर पिसाब बनाउने|Filter blood and make urine
दिमाग|brain|शरीरलाई नियन्त्रण गर्ने र सोच्ने|Control the body and think
सानो आन्द्रा|small intestine|पचेको खानाको पोषण सोस्ने|Take in nutrients from food
ठुलो आन्द्रा|large intestine|बाँकी खानाबाट पानी सोस्ने|Take water back from what is left of food
आँखा|eyes|हेर्ने|See
कान|ears|सुन्ने र सन्तुलन राख्ने|Hear and keep balance
नाक|nose|सुँघ्ने र हावा छान्ने|Smell and clean the air
दाँत|teeth|खाना चपाउने|Chew food
रातो रक्तकोष|red blood cells|शरीरभरि अक्सिजन बोक्ने|Carry oxygen around the body
सेतो रक्तकोष|white blood cells|रोगका कीटाणुसँग लड्ने|Fight germs
रगतका प्लेटलेट|platelets|रगत जमाउन मद्दत गर्ने|Help blood to clot
मुटु|heart|रगत पम्प गर्ने|Pump blood
हड्डीको ढाँचा|skeleton|शरीरलाई आड र आकार दिने|Support the body and give it shape
'''
  ),
  (
    question: ('{0} कुन प्रणालीको भाग हो?', 'Which body system is the {0} part of?'),
    rows: '''
पेट|stomach|पाचन प्रणाली|Digestive system
सानो आन्द्रा|small intestine|पाचन प्रणाली|Digestive system
खाना जाने नली|food pipe|पाचन प्रणाली|Digestive system
कलेजो|liver|पाचन प्रणाली|Digestive system
फोक्सो|lung|श्वासप्रश्वास प्रणाली|Breathing system
श्वास नली|windpipe|श्वासप्रश्वास प्रणाली|Breathing system
मुटु|heart|रक्तसञ्चार प्रणाली|Circulatory system
धमनी|artery|रक्तसञ्चार प्रणाली|Circulatory system
शिरा|vein|रक्तसञ्चार प्रणाली|Circulatory system
दिमाग|brain|स्नायु प्रणाली|Nervous system
मेरुदण्डभित्रको सुषुम्ना|spinal cord|स्नायु प्रणाली|Nervous system
खप्पर|skull|अस्थि प्रणाली|Skeletal system
करङ|rib|अस्थि प्रणाली|Skeletal system
तिघ्राको हड्डी|thigh bone|अस्थि प्रणाली|Skeletal system
'''
  ),
  (
    question: ('{0}को डाक्टरलाई के भनिन्छ?', 'What is a doctor for {0} called?'),
    rows: '''
आँखा|the eyes|आँखा रोग विशेषज्ञ (अफ्थाल्मोलोजिस्ट)|Ophthalmologist
दाँत|the teeth|दन्त चिकित्सक (डेन्टिस्ट)|Dentist
मुटु|the heart|मुटु रोग विशेषज्ञ (कार्डियोलोजिस्ट)|Cardiologist
बालबालिका|children|बाल रोग विशेषज्ञ (पेडियाट्रिसियन)|Paediatrician
छाला|the skin|छाला रोग विशेषज्ञ (डर्माटोलोजिस्ट)|Dermatologist
स्नायु र दिमाग|nerves and the brain|स्नायु रोग विशेषज्ञ (न्युरोलोजिस्ट)|Neurologist
हाडजोर्नीको शल्यक्रिया|bone and joint surgery|हाडजोर्नी विशेषज्ञ (अर्थोपेडिक सर्जन)|Orthopaedic surgeon
मृगौला|the kidneys|मृगौला रोग विशेषज्ञ (नेफ्रोलोजिस्ट)|Nephrologist
क्यान्सर|cancer|क्यान्सर रोग विशेषज्ञ (अङ्कोलोजिस्ट)|Oncologist
मानसिक स्वास्थ्य|mental health|मनोचिकित्सक (साइकियाट्रिस्ट)|Psychiatrist
'''
  ),
  (
    question: ('{0}को कमीले के हुन सक्छ?', 'What can a lack of {0} cause?'),
    rows: '''
भिटामिन ए|vitamin A|रतन्धो|Night blindness
भिटामिन सी|vitamin C|स्कर्भी|Scurvy
बच्चामा भिटामिन डी|vitamin D in children|रिकेट्स|Rickets
भिटामिन बी१|vitamin B1|बेरीबेरी|Beriberi
आयोडिन|iodine|गलगाँड|Goitre
शरीरमा पानी|water in the body|जलवियोजन|Dehydration
'''
  ),
];

const gkHealthSingles = '''
खाना खानुअघि सबैभन्दा पहिले के गर्नुपर्छ?|What should you do first before eating?|साबुनपानीले हात धुने|Wash hands with soap and water|टेलिभिजन हेर्ने|Watch television|सुत्ने|Sleep|दौडने|Run
दाँत दिनमा कम्तीमा कति पटक माझ्नुपर्छ?|At least how many times a day should you brush your teeth?|दुई पटक|Twice|हप्तामा एक पटक|Once a week|कहिल्यै होइन|Never|महिनामा एक पटक|Once a month
खोक्दा वा हाछ्युँ गर्दा के गर्नुपर्छ?|What should you do when you cough or sneeze?|रुमाल वा कुहिनाले नाक मुख छोप्ने|Cover nose and mouth with a cloth or elbow|अरूतिर फर्कने|Turn towards others|हत्केलामा खोकेर हात मिलाउने|Cough in the hand and shake hands|केही नगर्ने|Do nothing
पानी पिउन सुरक्षित बनाउने सजिलो तरिका कुन हो?|Which is an easy way to make water safe to drink?|राम्ररी उमाल्ने|Boil it well|घाममा एक छिन राख्ने|Leave it in the sun for a moment|चिनी हाल्ने|Add sugar|हल्लाउने|Shake it
झाडापखाला लाग्दा शरीरमा के घट्ने खतरा हुन्छ?|What does the body lose dangerously fast in diarrhoea?|पानी र लवण|Water and salts|हड्डी|Bones|कपाल|Hair|रगत मात्र|Only blood
झाडापखालामा दिइने घोललाई छोटकरीमा के भनिन्छ?|What is the drink given in diarrhoea called for short?|ओआरएस (पुनर्जलीय झोल)|ORS|एक्सरे|X-ray|डीएनए|DNA|सीपीयू|CPU
खोप किन लगाइन्छ?|Why are vaccines given?|रोग लाग्नुअघि बचाउन|To protect before a disease comes|भोक बढाउन|To make you hungry|उचाइ नाप्न|To measure height|निद्रा लगाउन|To make you sleep
लामखुट्टे बढ्न नदिन के गर्नुपर्छ?|How can you stop mosquitoes from breeding?|जमेको पानी हटाउने|Remove standing water|झ्याल खुला राख्ने|Keep windows open|फोहोर जम्मा गर्ने|Collect rubbish|बत्ती बालिराख्ने|Leave lights on
कुकुरले टोकेमा पहिले के गर्नुपर्छ?|What should you do first after a dog bite?|साबुनपानीले धेरै बेर धोएर तुरुन्त स्वास्थ्यकर्मीकहाँ जाने|Wash long with soap and water, then go to a health worker at once|बेसार मात्र लगाउने|Put on turmeric only|केही दिन पर्खने|Wait some days|घाउ लुकाउने|Hide the wound
सानो ठाउँमा पोल्दा पहिले के गर्नुपर्छ?|What should you do first for a small burn?|सफा चिसो पानी बगाउने|Run cool clean water over it|मञ्जन लगाउने|Put toothpaste on it|फोका फुटाउने|Break the blister|तेल लगाउने|Put oil on it
नाकबाट रगत बग्दा कसरी बस्नुपर्छ?|How should you sit when your nose bleeds?|अलि अगाडि निहुरेर नाकको नरम भाग च्याप्ने|Lean forward a little and pinch the soft part of the nose|टाउको पछाडि फर्काउने|Tip the head back|उत्तानो सुत्ने|Lie flat|दौडने|Run
विद्यालय जाने बालबालिकालाई रातमा करिब कति घण्टा निद्रा चाहिन्छ?|About how many hours of sleep does a school child need at night?|९ देखि १२ घण्टा|9 to 12 hours|३ देखि ४ घण्टा|3 to 4 hours|१ घण्टा|1 hour|१८ घण्टा|18 hours
वयस्कको मुटु आराम गर्दा मिनेटमा करिब कति पटक ढुक्ढुक गर्छ?|About how many times a minute does an adult heart beat at rest?|६० देखि १०० पटक|60 to 100|५ देखि १० पटक|5 to 10|३०० पटक|300|१००० पटक|1000
स्वस्थ मानिसको शरीरको सामान्य तापक्रम करिब कति हुन्छ?|About what is the normal body temperature?|३७° सेल्सियस|37°C|२७° सेल्सियस|27°C|४७° सेल्सियस|47°C|१००° सेल्सियस|100°C
दुधमा हड्डीका लागि चाहिने कुन खनिज धेरै हुन्छ?|Which mineral for bones is high in milk?|क्याल्सियम|Calcium|आयोडिन|Iodine|सुन|Gold|सोडियम|Sodium
रगत बनाउन चाहिने खनिज कुन हो?|Which mineral does the body need to make blood?|आइरन (फलाम तत्त्व)|Iron|चाँदी|Silver|सिसा|Lead|पारो|Mercury
गलगाँडबाट बच्न कस्तो नुन खानुपर्छ?|Which salt helps to prevent goitre?|आयोडिन मिसाइएको नुन|Iodised salt|बिरे नुन मात्र|Only black salt|बालुवा मिसिएको नुन|Salt with sand|जुनसुकै पुरानो नुन|Any old salt
चुरोटले मुख्य रूपमा शरीरको कुन अङ्गलाई हानि गर्छ?|Which organ does smoking harm most?|फोक्सो|Lungs|औँला|Fingers|कपाल|Hair|घुँडा|Knees
धेरै गुलियो खाँदा र दाँत नमाझ्दा के हुन सक्छ?|What can happen if you eat many sweets and do not brush?|दाँतमा किरा लाग्छ|Teeth decay|आँखा तेज हुन्छ|Eyes get sharper|कपाल बाक्लो हुन्छ|Hair gets thicker|हड्डी बढ्छ|Bones grow
साइकल चढ्दा टाउको जोगाउन के लगाउनुपर्छ?|What protects your head on a bicycle?|हेल्मेट|Helmet|टोपी|Cap|पछ्यौरी|Shawl|चस्मा|Glasses
कसैले नचिनेको औषधि दिएमा के गर्नुपर्छ?|What should you do if someone gives you an unknown medicine?|नखाने र ठुलो मानिसलाई भन्ने|Do not take it and tell an adult|तुरुन्त खाने|Take it at once|साथीलाई दिने|Give it to a friend|दुई गुणा खाने|Take double
मन धेरै दुःखी वा डराएको लाग्दा के गर्नु राम्रो हो?|What is good to do when you feel very sad or afraid?|विश्वास लाग्ने ठुलो मानिससँग कुरा गर्ने|Talk to an adult you trust|सबैबाट लुकाउने|Hide it from everyone|खाना छोड्ने|Stop eating|विद्यालय छोड्ने|Leave school
सन्तुलित आहार भनेको के हो?|What is a balanced diet?|विभिन्न पोषण मिलेको खाना|Food with different nutrients in the right amounts|भात मात्र|Only rice|मिठाइ मात्र|Only sweets|मासु मात्र|Only meat
आँखामा धुलो पर्दा के गर्नुपर्छ?|What should you do when dust gets in your eye?|सफा पानीले पखाल्ने|Rinse with clean water|जोडले मिच्ने|Rub hard|औँला हाल्ने|Put a finger in|साबुन लगाउने|Put soap in
''';

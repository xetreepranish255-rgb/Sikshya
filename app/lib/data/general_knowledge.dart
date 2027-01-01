/// A question with its answers. The first answer is the right one; the screen
/// mixes them. Texts are (Nepali, English).
class GkQuestion {
  const GkQuestion(this.question, this.answers, [this.fact]);

  final (String, String) question;
  final List<(String, String)> answers;

  /// One more thing to learn, shown with the answer. Only the written questions
  /// have it.
  final (String, String)? fact;

  (String, String) get right => answers.first;
}

/// Written for this app. Only facts that do not change from year to year, and
/// none that the usual sources disagree about.
const generalKnowledge = <((String, String), List<GkQuestion>)>[
  (
    ('नेपाल', 'Nepal'),
    [
      GkQuestion(
        ('संसारको सबैभन्दा अग्लो हिमाल कुन हो?', 'Which is the highest mountain in the world?'),
        [('सगरमाथा', 'Sagarmatha (Mount Everest)'), ('कञ्चनजङ्घा', 'Kanchenjunga'), ('मकालु', 'Makalu'), ('धौलागिरि', 'Dhaulagiri')],
        ('यसको उचाइ ८,८४८.८६ मिटर हो।', 'It is 8,848.86 metres high.'),
      ),
      GkQuestion(
        ('नेपालको सबैभन्दा लामो नदी कुन हो?', 'Which is the longest river in Nepal?'),
        [('कर्णाली', 'Karnali'), ('कोशी', 'Koshi'), ('बागमती', 'Bagmati'), ('मेची', 'Mechi')],
        ('कर्णाली नदीको नामबाट कर्णाली प्रदेशको नाम राखिएको हो।', 'Karnali Province is named after this river.'),
      ),
      GkQuestion(
        ('नेपालको सबैभन्दा ठुलो ताल कुन हो?', 'Which is the largest lake in Nepal?'),
        [('रारा ताल', 'Rara Lake'), ('फेवा ताल', 'Phewa Lake'), ('तिलिचो ताल', 'Tilicho Lake'), ('बेगनास ताल', 'Begnas Lake')],
        ('रारा ताल मुगु जिल्लामा छ।', 'Rara Lake is in Mugu District.'),
      ),
      GkQuestion(
        ('नेपालको राष्ट्रिय पन्छी कुन हो?', 'What is the national bird of Nepal?'),
        [('डाँफे', 'Danphe (Himalayan monal)'), ('मयूर', 'Peacock'), ('काग', 'Crow'), ('परेवा', 'Pigeon')],
        ('डाँफे हिमाली क्षेत्रमा पाइन्छ। भालेको प्वाँख धेरै रङको हुन्छ।', 'The danphe lives in the Himalaya. The male has feathers of many colours.'),
      ),
      GkQuestion(
        ('नेपालको राष्ट्रिय जनावर कुन हो?', 'What is the national animal of Nepal?'),
        [('गाई', 'Cow'), ('बाघ', 'Tiger'), ('गैँडा', 'Rhinoceros'), ('हात्ती', 'Elephant')],
        ('एकसिङ्गे गैँडा चितवन राष्ट्रिय निकुञ्जमा हेर्न सकिन्छ।', 'You can see the one-horned rhinoceros in Chitwan National Park.'),
      ),
      GkQuestion(
        ('नेपालको राष्ट्रिय फूल कुन हो?', 'What is the national flower of Nepal?'),
        [('लालीगुराँस', 'Rhododendron'), ('सयपत्री', 'Marigold'), ('कमल', 'Lotus'), ('गुलाफ', 'Rose')],
        ('लालीगुराँस वसन्त ऋतुमा पहाडका वनमा फुल्छ।', 'It flowers in the hill forests in spring.'),
      ),
      GkQuestion(
        ('नेपालमा कति ओटा प्रदेश छन्?', 'How many provinces does Nepal have?'),
        [('७', '7'), ('५', '5'), ('१४', '14'), ('७७', '77')],
        ('७७ चाहिँ जिल्लाको सङ्ख्या हो।', '77 is the number of districts.'),
      ),
      GkQuestion(
        ('गौतम बुद्धको जन्म कहाँ भएको थियो?', 'Where was Gautama Buddha born?'),
        [('लुम्बिनी', 'Lumbini'), ('जनकपुर', 'Janakpur'), ('पाटन', 'Patan'), ('गोरखा', 'Gorkha')],
        ('लुम्बिनी रुपन्देही जिल्लामा छ र विश्व सम्पदा सूचीमा पर्छ।', 'Lumbini is in Rupandehi District and is a World Heritage Site.'),
      ),
      GkQuestion(
        ('नेपालको राष्ट्रिय गानका शब्द कसले लेखेका हुन्?', "Who wrote the words of Nepal's national anthem?"),
        [('ब्याकुल माइला', 'Byakul Maila'), ('अम्बर गुरुङ', 'Ambar Gurung'), ('नारायण गोपाल', 'Narayan Gopal'), ('माधव घिमिरे', 'Madhav Ghimire')],
        ('यसको सङ्गीत अम्बर गुरुङले तयार गर्नुभएको हो।', 'The music was composed by Ambar Gurung.'),
      ),
      GkQuestion(
        ('नेपाली साहित्यका आदिकवि कसलाई भनिन्छ?', 'Who is called the first poet (Adikavi) of Nepali literature?'),
        [('भानुभक्त आचार्य', 'Bhanubhakta Acharya'), ('लेखनाथ पौड्याल', 'Lekhnath Paudyal'), ('मोतीराम भट्ट', 'Motiram Bhatta'), ('गोपालप्रसाद रिमाल', 'Gopal Prasad Rimal')],
        ('उहाँले रामायण नेपाली भाषामा लेख्नुभयो।', 'He put the Ramayana into Nepali.'),
      ),
      GkQuestion(
        ('"मुनामदन" कसले लेखेका हुन्?', 'Who wrote "Muna Madan"?'),
        [('लक्ष्मीप्रसाद देवकोटा', 'Laxmi Prasad Devkota'), ('भानुभक्त आचार्य', 'Bhanubhakta Acharya'), ('पारिजात', 'Parijat'), ('बालकृष्ण सम', 'Balkrishna Sama')],
        ('देवकोटालाई महाकवि भनिन्छ।', 'Devkota is called Mahakavi, the great poet.'),
      ),
      GkQuestion(
        ('नेपालमा गणतन्त्र कहिले घोषणा भयो?', 'When was Nepal declared a republic?'),
        [('२०६५ जेठ १५', '15 Jestha 2065 BS'), ('२००७ फागुन ७', '7 Falgun 2007 BS'), ('२०४७ कात्तिक २३', '23 Kartik 2047 BS'), ('२०७२ असोज ३', '3 Asoj 2072 BS')],
        ('त्यसैले जेठ १५ गते गणतन्त्र दिवस मनाइन्छ।', 'This is why Republic Day is on 15 Jestha.'),
      ),
      GkQuestion(
        ('नेपालको अहिलेको संविधान कहिले जारी भयो?', "When was Nepal's present constitution issued?"),
        [('२०७२ असोज ३', '3 Asoj 2072 BS'), ('२०६५ जेठ १५', '15 Jestha 2065 BS'), ('२०१५ फागुन १', '1 Falgun 2015 BS'), ('२०६३ माघ १', '1 Magh 2063 BS')],
        ('असोज ३ गते संविधान दिवस मनाइन्छ।', 'Constitution Day is on 3 Asoj.'),
      ),
      GkQuestion(
        ('सन् १९५३ मा एडमन्ड हिलारीसँग सगरमाथा चढ्ने को थिए?', 'Who climbed Mount Everest with Edmund Hillary in 1953?'),
        [('तेन्जिङ नोर्गे शेर्पा', 'Tenzing Norgay Sherpa'), ('आङरिता शेर्पा', 'Ang Rita Sherpa'), ('बाबुछिरी शेर्पा', 'Babu Chiri Sherpa'), ('आपा शेर्पा', 'Apa Sherpa')],
        ('उहाँहरू मे २९ मा चुचुरोमा पुग्नुभयो।', 'They reached the top on 29 May.'),
      ),
      GkQuestion(
        ('सगरमाथा चढ्ने पहिलो नेपाली महिला को हुन्?', 'Who was the first Nepali woman to climb Mount Everest?'),
        [('पासाङ ल्हामु शेर्पा', 'Pasang Lhamu Sherpa'), ('लाक्पा शेर्पा', 'Lhakpa Sherpa'), ('जुन्को ताबेई', 'Junko Tabei'), ('पेम्बा डोमा शेर्पा', 'Pemba Doma Sherpa')],
        ('उहाँ सन् १९९३ मा चुचुरोमा पुग्नुभयो।', 'She reached the top in 1993.'),
      ),
      GkQuestion(
        ('नेपालको पहिलो राष्ट्रिय निकुञ्ज कुन हो?', 'Which was the first national park in Nepal?'),
        [('चितवन राष्ट्रिय निकुञ्ज', 'Chitwan National Park'), ('रारा राष्ट्रिय निकुञ्ज', 'Rara National Park'), ('लाङटाङ राष्ट्रिय निकुञ्ज', 'Langtang National Park'), ('बाँके राष्ट्रिय निकुञ्ज', 'Banke National Park')],
        ('यो सन् १९७३ मा स्थापना भएको हो।', 'It was set up in 1973.'),
      ),
      GkQuestion(
        ('क्षेत्रफलमा नेपालको सबैभन्दा ठुलो जिल्ला कुन हो?', 'Which is the largest district of Nepal by area?'),
        [('डोल्पा', 'Dolpa'), ('झापा', 'Jhapa'), ('भक्तपुर', 'Bhaktapur'), ('कास्की', 'Kaski')],
        ('फोक्सुण्डो ताल डोल्पा जिल्लामा छ।', 'Phoksundo Lake is in Dolpa.'),
      ),
      GkQuestion(
        ('क्षेत्रफलमा नेपालको सबैभन्दा सानो जिल्ला कुन हो?', 'Which is the smallest district of Nepal by area?'),
        [('भक्तपुर', 'Bhaktapur'), ('मनाङ', 'Manang'), ('इलाम', 'Ilam'), ('चितवन', 'Chitwan')],
        ('न्यातपोल मन्दिर भक्तपुरमा छ।', 'The Nyatapola Temple is in Bhaktapur.'),
      ),
      GkQuestion(
        ('नेपालको झन्डा अरू देशको भन्दा किन फरक छ?', "How is Nepal's flag different from those of other countries?"),
        [('यो चारपाटे छैन', 'It does not have four sides'), ('यसमा रङ छैन', 'It has no colour'), ('यो गोलो छ', 'It is round'), ('यसमा अक्षर लेखिएको छ', 'It has words on it')],
        ('झन्डामा चन्द्रमा र सूर्यको चित्र छ।', 'The flag shows the moon and the sun.'),
      ),
      GkQuestion(
        ('नेपालको प्रमाणिक समय विश्व समय (UTC) भन्दा कति अगाडि छ?', 'How far is Nepal time ahead of world time (UTC)?'),
        [('५ घण्टा ४५ मिनेट', '5 hours 45 minutes'), ('५ घण्टा ३० मिनेट', '5 hours 30 minutes'), ('६ घण्टा', '6 hours'), ('४ घण्टा १५ मिनेट', '4 hours 15 minutes')],
        ('भारतको समय ५ घण्टा ३० मिनेट अगाडि छ, त्यसैले नेपाल भारतभन्दा १५ मिनेट अगाडि छ।', 'India is 5 hours 30 minutes ahead, so Nepal is 15 minutes ahead of India.'),
      ),
    ],
  ),
  (
    ('संसार', 'World'),
    [
      GkQuestion(
        ('संसारको सबैभन्दा ठुलो महासागर कुन हो?', 'Which is the largest ocean?'),
        [('प्रशान्त महासागर', 'Pacific Ocean'), ('हिन्द महासागर', 'Indian Ocean'), ('एटलान्टिक महासागर', 'Atlantic Ocean'), ('आर्कटिक महासागर', 'Arctic Ocean')],
        ('आर्कटिक सबैभन्दा सानो महासागर हो।', 'The Arctic is the smallest ocean.'),
      ),
      GkQuestion(
        ('सबैभन्दा ठुलो महादेश कुन हो?', 'Which is the largest continent?'),
        [('एसिया', 'Asia'), ('अफ्रिका', 'Africa'), ('युरोप', 'Europe'), ('अस्ट्रेलिया', 'Australia')],
        ('नेपाल एसिया महादेशमा पर्छ।', 'Nepal is in Asia.'),
      ),
      GkQuestion(
        ('क्षेत्रफलमा संसारको सबैभन्दा ठुलो देश कुन हो?', 'Which is the largest country by area?'),
        [('रुस', 'Russia'), ('चीन', 'China'), ('क्यानडा', 'Canada'), ('भारत', 'India')],
        ('रुस युरोप र एसिया दुवै महादेशमा फैलिएको छ।', 'Russia lies in both Europe and Asia.'),
      ),
      GkQuestion(
        ('संसारको सबैभन्दा सानो देश कुन हो?', 'Which is the smallest country in the world?'),
        [('भ्याटिकन सिटी', 'Vatican City'), ('माल्दिभ्स', 'Maldives'), ('भुटान', 'Bhutan'), ('सिङ्गापुर', 'Singapore')],
        ('यो इटालीको रोम सहरभित्र छ।', 'It is inside the city of Rome in Italy.'),
      ),
      GkQuestion(
        ('संसारको सबैभन्दा ठुलो तातो मरुभूमि कुन हो?', 'Which is the largest hot desert in the world?'),
        [('सहारा', 'Sahara'), ('थार', 'Thar'), ('गोबी', 'Gobi'), ('कालाहारी', 'Kalahari')],
        ('सहारा मरुभूमि अफ्रिकामा छ।', 'The Sahara is in Africa.'),
      ),
      GkQuestion(
        ('जापानको राजधानी कुन हो?', 'What is the capital of Japan?'),
        [('टोकियो', 'Tokyo'), ('ओसाका', 'Osaka'), ('बेइजिङ', 'Beijing'), ('सियोल', 'Seoul')],
        ('बेइजिङ चीनको र सियोल दक्षिण कोरियाको राजधानी हो।', 'Beijing is the capital of China, and Seoul of South Korea.'),
      ),
      GkQuestion(
        ('अस्ट्रेलियाको राजधानी कुन हो?', 'What is the capital of Australia?'),
        [('क्यानबेरा', 'Canberra'), ('सिड्नी', 'Sydney'), ('मेलबर्न', 'Melbourne'), ('पर्थ', 'Perth')],
        ('धेरैले सिड्नी सोच्छन्, तर राजधानी क्यानबेरा हो।', 'Many people think it is Sydney, but it is Canberra.'),
      ),
      GkQuestion(
        ('चीनको प्रसिद्ध लामो पर्खाललाई के भनिन्छ?', 'What is the famous long wall in China called?'),
        [('ग्रेट वाल', 'The Great Wall'), ('बर्लिन वाल', 'The Berlin Wall'), ('रातो किल्ला', 'The Red Fort'), ('कोलोसियम', 'The Colosseum')],
        ('कोलोसियम इटालीको रोममा छ।', 'The Colosseum is in Rome, Italy.'),
      ),
      GkQuestion(
        ('संयुक्त राष्ट्रसङ्घको मुख्य कार्यालय कहाँ छ?', 'Where is the head office of the United Nations?'),
        [('न्युयोर्क', 'New York'), ('लन्डन', 'London'), ('पेरिस', 'Paris'), ('नयाँ दिल्ली', 'New Delhi')],
        ('संयुक्त राष्ट्रसङ्घ सन् १९४५ मा स्थापना भयो। नेपाल सन् १९५५ मा सदस्य बन्यो।', 'The UN began in 1945. Nepal joined in 1955.'),
      ),
      GkQuestion(
        ('सार्कको सचिवालय कहाँ छ?', 'Where is the SAARC Secretariat?'),
        [('काठमाडौँ', 'Kathmandu'), ('ढाका', 'Dhaka'), ('कोलम्बो', 'Colombo'), ('नयाँ दिल्ली', 'New Delhi')],
        ('सार्क दक्षिण एसियाली देशहरूको सङ्गठन हो।', 'SAARC is a group of South Asian countries.'),
      ),
      GkQuestion(
        ('जापानको मुद्रा कुन हो?', 'What is the currency of Japan?'),
        [('येन', 'Yen'), ('युआन', 'Yuan'), ('डलर', 'Dollar'), ('रुपैयाँ', 'Rupee')],
        ('युआन चीनको मुद्रा हो।', 'The yuan is the currency of China.'),
      ),
      GkQuestion(
        ('गिजाका पिरामिड कुन देशमा छन्?', 'In which country are the pyramids of Giza?'),
        [('इजिप्ट', 'Egypt'), ('ग्रिस', 'Greece'), ('भारत', 'India'), ('मेक्सिको', 'Mexico')],
        ('ती प्राचीन राजाका चिहान हुन्।', 'They are the tombs of ancient kings.'),
      ),
      GkQuestion(
        ('ताजमहल कहाँ छ?', 'Where is the Taj Mahal?'),
        [('आग्रा, भारत', 'Agra, India'), ('लाहोर, पाकिस्तान', 'Lahore, Pakistan'), ('ढाका, बङ्गलादेश', 'Dhaka, Bangladesh'), ('काबुल, अफगानिस्तान', 'Kabul, Afghanistan')],
        ('यो शाहजहाँले मुमताज महलको सम्झनामा बनाउन लगाएका हुन्।', 'Shah Jahan had it built in memory of Mumtaz Mahal.'),
      ),
      GkQuestion(
        ('नेपालका छिमेकी देश कुन कुन हुन्?', 'Which countries share a border with Nepal?'),
        [('भारत र चीन', 'India and China'), ('भारत र भुटान', 'India and Bhutan'), ('चीन र पाकिस्तान', 'China and Pakistan'), ('भारत र बङ्गलादेश', 'India and Bangladesh')],
        ('नेपाल भूपरिवेष्टित देश हो, यसको समुद्र छैन।', 'Nepal is landlocked: it has no sea.'),
      ),
      GkQuestion(
        ('पृथ्वीको सतहमा सबैभन्दा धेरै के छ?', "What covers most of the Earth's surface?"),
        [('पानी', 'Water'), ('वन', 'Forest'), ('मरुभूमि', 'Desert'), ('हिउँ', 'Snow')],
        ('करिब ७१ प्रतिशत सतह पानीले ढाकेको छ।', 'Water covers about 71 percent of it.'),
      ),
    ],
  ),
  (
    ('विज्ञान र स्वास्थ्य', 'Science and health'),
    [
      GkQuestion(
        ('सौर्यमण्डलको सबैभन्दा ठुलो ग्रह कुन हो?', 'Which is the largest planet in the solar system?'),
        [('बृहस्पति', 'Jupiter'), ('शनि', 'Saturn'), ('पृथ्वी', 'Earth'), ('मङ्गल', 'Mars')],
        ('शनि दोस्रो ठुलो ग्रह हो।', 'Saturn is the second largest.'),
      ),
      GkQuestion(
        ('सूर्यको सबैभन्दा नजिकको ग्रह कुन हो?', 'Which planet is nearest to the Sun?'),
        [('बुध', 'Mercury'), ('शुक्र', 'Venus'), ('पृथ्वी', 'Earth'), ('वरुण', 'Neptune')],
        ('पृथ्वी सूर्यबाट तेस्रो ग्रह हो।', 'Earth is the third planet from the Sun.'),
      ),
      GkQuestion(
        ('कुन ग्रहलाई "रातो ग्रह" भनिन्छ?', 'Which planet is called the "Red Planet"?'),
        [('मङ्गल', 'Mars'), ('शुक्र', 'Venus'), ('बृहस्पति', 'Jupiter'), ('शनि', 'Saturn')],
        ('यसको माटोमा भएको फलामको खियाले रातो देखिन्छ।', 'Rusted iron in its soil makes it look red.'),
      ),
      GkQuestion(
        ('पानीको रासायनिक सूत्र के हो?', 'What is the chemical formula of water?'),
        [('H₂O', 'H₂O'), ('CO₂', 'CO₂'), ('O₂', 'O₂'), ('NaCl', 'NaCl')],
        ('NaCl खाने नुनको सूत्र हो।', 'NaCl is common salt.'),
      ),
      GkQuestion(
        ('वयस्क मानिसको शरीरमा कति ओटा हड्डी हुन्छन्?', 'How many bones does an adult human have?'),
        [('२०६', '206'), ('१०६', '106'), ('३०६', '306'), ('३२', '32')],
        ('३२ चाहिँ वयस्कको पूरा दाँतको सङ्ख्या हो।', '32 is the full number of adult teeth.'),
      ),
      GkQuestion(
        ('खाना बनाउन बिरुवाले हावाबाट कुन ग्यास लिन्छ?', 'Which gas do plants take from the air to make food?'),
        [('कार्बन डाइअक्साइड', 'Carbon dioxide'), ('अक्सिजन', 'Oxygen'), ('नाइट्रोजन', 'Nitrogen'), ('हाइड्रोजन', 'Hydrogen')],
        ('यो क्रियालाई प्रकाश संश्लेषण भनिन्छ। यसमा अक्सिजन निस्कन्छ।', 'This is photosynthesis. It gives out oxygen.'),
      ),
      GkQuestion(
        ('शरीरभरि रगत पठाउने अङ्ग कुन हो?', 'Which organ pumps blood around the body?'),
        [('मुटु', 'Heart'), ('फोक्सो', 'Lungs'), ('कलेजो', 'Liver'), ('मृगौला', 'Kidneys')],
        ('मृगौलाले रगत सफा गर्छ।', 'The kidneys clean the blood.'),
      ),
      GkQuestion(
        ('शरीरको सबैभन्दा ठुलो अङ्ग कुन हो?', 'Which is the largest organ of the body?'),
        [('छाला', 'Skin'), ('मुटु', 'Heart'), ('पेट', 'Stomach'), ('आँखा', 'Eye')],
        ('छालाले कीटाणुबाट जोगाउँछ।', 'Skin protects us from germs.'),
      ),
      GkQuestion(
        ('औलो (मलेरिया) रोग केबाट सर्छ?', 'How does malaria spread?'),
        [('लामखुट्टेको टोकाइ', 'Mosquito bites'), ('बासी खाना', 'Stale food'), ('चिसो हावा', 'Cold wind'), ('फोहोर हात', 'Dirty hands')],
        ('झुल टाँगेर सुत्दा लामखुट्टेबाट बच्न सकिन्छ।', 'Sleeping under a net protects you from mosquitoes.'),
      ),
      GkQuestion(
        ('घामको मद्दतले छालाले कुन भिटामिन बनाउँछ?', 'Which vitamin does the skin make with the help of sunlight?'),
        [('भिटामिन डी', 'Vitamin D'), ('भिटामिन सी', 'Vitamin C'), ('भिटामिन ए', 'Vitamin A'), ('भिटामिन के', 'Vitamin K')],
        ('भिटामिन डीले हड्डी बलियो बनाउन मद्दत गर्छ।', 'Vitamin D helps to keep bones strong.'),
      ),
      GkQuestion(
        ('गुरुत्वाकर्षणको नियम कसले दिएका हुन्?', 'Who gave the law of gravitation?'),
        [('आइज्याक न्युटन', 'Isaac Newton'), ('थोमस एडिसन', 'Thomas Edison'), ('मेरी क्युरी', 'Marie Curie'), ('चार्ल्स डार्विन', 'Charles Darwin')],
        ('गुरुत्वाकर्षणले गर्दा फ्याँकेको बल तल झर्छ।', 'Gravity is why a ball you throw comes down.'),
      ),
      GkQuestion(
        ('पेनिसिलिन कसले पत्ता लगाएका हुन्?', 'Who discovered penicillin?'),
        [('अलेक्जेन्डर फ्लेमिङ', 'Alexander Fleming'), ('आइज्याक न्युटन', 'Isaac Newton'), ('ग्राहम बेल', 'Alexander Graham Bell'), ('अल्बर्ट आइन्स्टाइन', 'Albert Einstein')],
        ('पेनिसिलिन जीवाणु मार्ने औषधी हो। यो सन् १९२८ मा पत्ता लाग्यो।', 'Penicillin kills bacteria. It was discovered in 1928.'),
      ),
      GkQuestion(
        ('समुद्र सतहमा पानी कति तापक्रममा उम्लन्छ?', 'At what temperature does water boil at sea level?'),
        [('१००° सेल्सियस', '100°C'), ('०° सेल्सियस', '0°C'), ('५०° सेल्सियस', '50°C'), ('२००° सेल्सियस', '200°C')],
        ('अग्लो हिमालमा पानी योभन्दा कम तापक्रममै उम्लन्छ।', 'High in the mountains water boils at a lower temperature.'),
      ),
      GkQuestion(
        ('प्रकृतिमा पाइने चिनिएका खनिजमध्ये सबैभन्दा कडा कुन हो?', 'Which is the hardest of the common natural minerals?'),
        [('हिरा', 'Diamond'), ('सुन', 'Gold'), ('चक', 'Chalk'), ('फलामको धाउ', 'Iron ore')],
        ('हिरा कार्बनबाट बनेको हुन्छ।', 'Diamond is made of carbon.'),
      ),
      GkQuestion(
        ('चट्याङ पर्दा पहिले के थाहा पाइन्छ?', 'When lightning strikes far away, what reaches us first?'),
        [('उज्यालो', 'The light'), ('आवाज', 'The sound'), ('दुवै सँगै', 'Both together'), ('गन्ध', 'The smell')],
        ('प्रकाश आवाजभन्दा धेरै छिटो हिँड्छ। चट्याङ पर्दा घरभित्र बस्नुपर्छ।', 'Light travels much faster than sound. Stay indoors during lightning.'),
      ),
    ],
  ),
  (
    ('खेल र संस्कृति', 'Sports and culture'),
    [
      GkQuestion(
        ('फुटबलमा एउटा टोलीका कति खेलाडी मैदानमा हुन्छन्?', 'How many players of one football team are on the field?'),
        [('११', '11'), ('७', '7'), ('९', '9'), ('१५', '15')],
        ('तीमध्ये एक जना गोलकिपर हुन्छ।', 'One of them is the goalkeeper.'),
      ),
      GkQuestion(
        ('सन् २०१७ मा सरकारले कुन खेललाई राष्ट्रिय खेल घोषणा गर्‍यो?', 'Which game did the government name the national game of Nepal in 2017?'),
        [('भलिबल', 'Volleyball'), ('कबड्डी', 'Kabaddi'), ('क्रिकेट', 'Cricket'), ('फुटबल', 'Football')],
        ('त्यसअघि धेरैले डन्डीबियोलाई राष्ट्रिय खेल मान्थे।', 'Before that, many people thought of dandi biyo as the national game.'),
      ),
      GkQuestion(
        ('ओलम्पिकको चिह्नमा कति ओटा गोला छन्?', 'How many rings are in the Olympic symbol?'),
        [('५', '5'), ('४', '4'), ('६', '6'), ('७', '7')],
        ('गोलाहरू संसारका खेलाडी एक ठाउँमा भेला हुनुको चिह्न हुन्।', 'The joined rings stand for athletes of the world coming together.'),
      ),
      GkQuestion(
        ('बुद्धिचाल (चेस) को बोर्डमा कति ओटा कोठा हुन्छन्?', 'How many squares are on a chessboard?'),
        [('६४', '64'), ('३२', '32'), ('४८', '48'), ('१००', '100')],
        ('८ लहर र ८ स्तम्भ हुन्छन्: ८ × ८ = ६४।', 'There are 8 rows and 8 columns: 8 × 8 = 64.'),
      ),
      GkQuestion(
        ('भलिबलमा एउटा टोलीका कति खेलाडी कोर्टमा हुन्छन्?', 'How many players of one volleyball team are on the court?'),
        [('६', '6'), ('५', '5'), ('११', '11'), ('९', '9')],
        ('बास्केटबलमा भने ५ जना हुन्छन्।', 'In basketball there are 5.'),
      ),
      GkQuestion(
        ('दसैँमा ठुलाबडाले टीकासँगै के लगाइदिन्छन्?', 'What do elders give together with tika at Dashain?'),
        [('जमरा', 'Jamara'), ('रङ', 'Coloured powder'), ('राखी', 'Rakhi'), ('तिलको लड्डु', 'Sesame sweets')],
        ('जमरा घटस्थापनाका दिन राखिन्छ।', 'Jamara is sown on the day of Ghatasthapana.'),
      ),
      GkQuestion(
        ('दिदीबहिनीले दाजुभाइलाई टीका लगाइदिने चाड कुन हो?', 'At which festival do sisters put tika on their brothers?'),
        [('तिहार', 'Tihar'), ('होली', 'Holi'), ('तीज', 'Teej'), ('माघे सङ्क्रान्ति', 'Maghe Sankranti')],
        ('तिहारमा काग, कुकुर र गाईको पनि पूजा गरिन्छ।', 'Crows, dogs and cows are also honoured at Tihar.'),
      ),
      GkQuestion(
        ('छठ पर्वमा कसको पूजा गरिन्छ?', 'Who is worshipped at Chhath?'),
        [('सूर्य', 'The Sun'), ('चन्द्रमा', 'The Moon'), ('नाग', 'The serpent'), ('हिमाल', 'The mountains')],
        ('अस्ताउँदो र उदाउँदो दुवै सूर्यलाई अर्घ्य दिइन्छ।', 'Offerings are made to both the setting and the rising sun.'),
      ),
      GkQuestion(
        ('रङ खेलेर मनाइने चाड कुन हो?', 'Which festival is celebrated with colours?'),
        [('होली', 'Holi'), ('दसैँ', 'Dashain'), ('छठ', 'Chhath'), ('जनै पूर्णिमा', 'Janai Purnima')],
        ('होली फागुन पूर्णिमाको समयमा पर्छ।', 'Holi is around the full moon of Falgun.'),
      ),
      GkQuestion(
        ('मादल कस्तो बाजा हो?', 'What kind of instrument is the madal?'),
        [('हातले बजाउने बाजा', 'A drum played with the hands'), ('फुकेर बजाउने बाजा', 'One that you blow'), ('तार भएको बाजा', 'One with strings'), ('घण्टी', 'A bell')],
        ('सारङ्गीमा तार हुन्छ र बाँसुरी फुकेर बजाइन्छ।', 'The sarangi has strings, and the bansuri is blown.'),
      ),
    ],
  ),
];

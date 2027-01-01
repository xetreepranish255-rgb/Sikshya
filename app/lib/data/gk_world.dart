/// Country|capital in Nepali and English|continent|currency. Countries whose
/// capital is disputed, shared or about to move are left out. A dash leaves
/// that question out: for countries in two continents, and for currencies that
/// share their name or may change.
const gkCountries = '''
नेपाल|Nepal|काठमाडौँ|Kathmandu|A|रुपैयाँ|Rupee
भारत|India|नयाँ दिल्ली|New Delhi|A|-|-
चीन|China|बेइजिङ|Beijing|A|युआन|Yuan
जापान|Japan|टोकियो|Tokyo|A|-|-
भुटान|Bhutan|थिम्पु|Thimphu|A|ङुल्ट्रम|Ngultrum
बङ्गलादेश|Bangladesh|ढाका|Dhaka|A|टाका|Taka
पाकिस्तान|Pakistan|इस्लामाबाद|Islamabad|A|-|-
अफगानिस्तान|Afghanistan|काबुल|Kabul|A|अफगानी|Afghani
माल्दिभ्स|the Maldives|माले|Malé|A|रुफिया|Rufiyaa
म्यानमार|Myanmar|नेपिडो|Naypyidaw|A|क्यात|Kyat
थाइल्यान्ड|Thailand|बैंकक|Bangkok|A|भात|Baht
भियतनाम|Vietnam|हनोई|Hanoi|A|डोङ|Dong
लाओस|Laos|भियन्टियान|Vientiane|A|किप|Kip
कम्बोडिया|Cambodia|नोम पेन्ह|Phnom Penh|A|रियल|Riel
फिलिपिन्स|the Philippines|मनिला|Manila|A|-|-
मलेसिया|Malaysia|क्वालालम्पुर|Kuala Lumpur|A|रिङ्गिट|Ringgit
ब्रुनाई|Brunei|बन्दर सेरी बेगवान|Bandar Seri Begawan|A|-|-
टिमोर लेस्टे|Timor-Leste|दिली|Dili|A|-|-
दक्षिण कोरिया|South Korea|सियोल|Seoul|A|-|-
उत्तर कोरिया|North Korea|प्योङयाङ|Pyongyang|A|-|-
मङ्गोलिया|Mongolia|उलानबटार|Ulaanbaatar|A|तुग्रिक|Tugrik
इरान|Iran|तेहरान|Tehran|A|-|-
इराक|Iraq|बगदाद|Baghdad|A|-|-
साउदी अरब|Saudi Arabia|रियाद|Riyadh|A|-|-
संयुक्त अरब इमिरेट्स|the United Arab Emirates|अबुधाबी|Abu Dhabi|A|दिर्हाम|Dirham
कतार|Qatar|दोहा|Doha|A|-|-
ओमान|Oman|मस्कट|Muscat|A|-|-
बहराइन|Bahrain|मनामा|Manama|A|-|-
जोर्डन|Jordan|अम्मान|Amman|A|-|-
सिरिया|Syria|दमस्कस|Damascus|A|-|-
लेबनान|Lebanon|बेरुत|Beirut|A|-|-
उज्बेकिस्तान|Uzbekistan|तास्कन्द|Tashkent|A|सोम|Som
तुर्कमेनिस्तान|Turkmenistan|अश्गाबात|Ashgabat|A|मनात|Manat
किर्गिजस्तान|Kyrgyzstan|बिस्केक|Bishkek|A|-|-
ताजिकिस्तान|Tajikistan|दुशान्बे|Dushanbe|A|-|-
रुस|Russia|मस्को|Moscow|-|रुबल|Ruble
टर्की|Türkiye|अङ्कारा|Ankara|-|लिरा|Lira
काजकस्तान|Kazakhstan|अस्ताना|Astana|-|टेङ्गे|Tenge
अजरबैजान|Azerbaijan|बाकु|Baku|-|-|-
जर्जिया|Georgia|टिबिलिसी|Tbilisi|-|लारी|Lari
आर्मेनिया|Armenia|येरेभान|Yerevan|-|ड्राम|Dram
साइप्रस|Cyprus|निकोसिया|Nicosia|-|-|-
बेलायत|the United Kingdom|लन्डन|London|E|पाउन्ड|Pound
फ्रान्स|France|पेरिस|Paris|E|युरो|Euro
जर्मनी|Germany|बर्लिन|Berlin|E|युरो|Euro
इटाली|Italy|रोम|Rome|E|युरो|Euro
स्पेन|Spain|म्याड्रिड|Madrid|E|युरो|Euro
पोर्चुगल|Portugal|लिस्बन|Lisbon|E|युरो|Euro
नेदरल्यान्ड्स|the Netherlands|एम्स्टर्डम|Amsterdam|E|युरो|Euro
बेल्जियम|Belgium|ब्रसेल्स|Brussels|E|युरो|Euro
स्विट्जरल्यान्ड|Switzerland|बर्न|Bern|E|फ्र्याङ्क|Franc
अस्ट्रिया|Austria|भियना|Vienna|E|युरो|Euro
पोल्यान्ड|Poland|वार्सा|Warsaw|E|ज्लोटी|Zloty
चेक गणतन्त्र|the Czech Republic|प्राग|Prague|E|कोरुना|Koruna
हङ्गेरी|Hungary|बुडापेस्ट|Budapest|E|फोरिन्ट|Forint
ग्रिस|Greece|एथेन्स|Athens|E|युरो|Euro
स्विडेन|Sweden|स्टकहोम|Stockholm|E|क्रोना|Krona
नर्वे|Norway|ओस्लो|Oslo|E|-|-
डेनमार्क|Denmark|कोपनहेगन|Copenhagen|E|-|-
फिनल्यान्ड|Finland|हेल्सिन्की|Helsinki|E|युरो|Euro
आइसल्यान्ड|Iceland|रेक्जाभिक|Reykjavik|E|-|-
आयरल्यान्ड|Ireland|डब्लिन|Dublin|E|युरो|Euro
युक्रेन|Ukraine|किएभ|Kyiv|E|ह्रिभ्निया|Hryvnia
रोमानिया|Romania|बुखारेस्ट|Bucharest|E|-|-
बुल्गेरिया|Bulgaria|सोफिया|Sofia|E|-|-
सर्बिया|Serbia|बेलग्रेड|Belgrade|E|-|-
क्रोएसिया|Croatia|जाग्रेब|Zagreb|E|-|-
स्लोभाकिया|Slovakia|ब्राटिस्लाभा|Bratislava|E|-|-
स्लोभेनिया|Slovenia|ल्युब्लियाना|Ljubljana|E|-|-
इस्टोनिया|Estonia|टालिन|Tallinn|E|-|-
लाटभिया|Latvia|रिगा|Riga|E|-|-
लिथुआनिया|Lithuania|भिल्नियस|Vilnius|E|-|-
बेलारुस|Belarus|मिन्स्क|Minsk|E|-|-
अल्बानिया|Albania|तिराना|Tirana|E|-|-
माल्टा|Malta|भालेटा|Valletta|E|-|-
बोस्निया हर्जगोभिना|Bosnia and Herzegovina|साराजेभो|Sarajevo|E|-|-
उत्तर म्यासेडोनिया|North Macedonia|स्कोप्ये|Skopje|E|-|-
मोल्डोभा|Moldova|किसिनाउ|Chisinau|E|-|-
मोन्टेनेग्रो|Montenegro|पोड्गोरिका|Podgorica|E|-|-
इजिप्ट|Egypt|काइरो|Cairo|F|-|-
केन्या|Kenya|नैरोबी|Nairobi|F|-|-
इथियोपिया|Ethiopia|अदिस अबाबा|Addis Ababa|F|बिर|Birr
नाइजेरिया|Nigeria|अबुजा|Abuja|F|नाइरा|Naira
घाना|Ghana|आक्रा|Accra|F|सेडी|Cedi
मोरक्को|Morocco|रबात|Rabat|F|-|-
अल्जेरिया|Algeria|अल्जियर्स|Algiers|F|-|-
ट्युनिसिया|Tunisia|ट्युनिस|Tunis|F|-|-
लिबिया|Libya|त्रिपोली|Tripoli|F|-|-
सुडान|Sudan|खार्तुम|Khartoum|F|-|-
दक्षिण सुडान|South Sudan|जुबा|Juba|F|-|-
युगान्डा|Uganda|कम्पाला|Kampala|F|-|-
रुवान्डा|Rwanda|किगाली|Kigali|F|-|-
तान्जानिया|Tanzania|डोडोमा|Dodoma|F|-|-
जाम्बिया|Zambia|लुसाका|Lusaka|F|क्वाचा|Kwacha
जिम्बाब्वे|Zimbabwe|हरारे|Harare|F|-|-
मोजाम्बिक|Mozambique|मापुटो|Maputo|F|-|-
माडागास्कर|Madagascar|अन्टानानारिभो|Antananarivo|F|-|-
नामिबिया|Namibia|विन्डहोक|Windhoek|F|-|-
बोत्स्वाना|Botswana|ग्याबोरोन|Gaborone|F|पुला|Pula
अङ्गोला|Angola|लुआन्डा|Luanda|F|-|-
सेनेगल|Senegal|डकार|Dakar|F|-|-
माली|Mali|बामाको|Bamako|F|-|-
सोमालिया|Somalia|मोगादिसु|Mogadishu|F|-|-
मरिसस|Mauritius|पोर्ट लुइस|Port Louis|F|-|-
क्यामरुन|Cameroon|याउन्डे|Yaoundé|F|-|-
सेसेल्स|Seychelles|भिक्टोरिया|Victoria|F|-|-
मलावी|Malawi|लिलोङ्वे|Lilongwe|F|-|-
संयुक्त राज्य अमेरिका|the United States|वासिङ्टन डीसी|Washington, D.C.|N|डलर|Dollar
क्यानडा|Canada|ओटावा|Ottawa|N|-|-
मेक्सिको|Mexico|मेक्सिको सिटी|Mexico City|N|पेसो|Peso
क्युबा|Cuba|हभाना|Havana|N|-|-
जमैका|Jamaica|किङ्स्टन|Kingston|N|-|-
कोस्टारिका|Costa Rica|सान होसे|San José|N|-|-
होन्डुरस|Honduras|तेगुसिगाल्पा|Tegucigalpa|N|-|-
निकारागुवा|Nicaragua|मनाग्वा|Managua|N|-|-
हाइटी|Haiti|पोर्ट अ प्रिन्स|Port-au-Prince|N|-|-
डोमिनिकन गणतन्त्र|the Dominican Republic|सान्टो डोमिङ्गो|Santo Domingo|N|-|-
बहामास|the Bahamas|नासाउ|Nassau|N|-|-
बार्बाडोस|Barbados|ब्रिजटाउन|Bridgetown|N|-|-
ब्राजिल|Brazil|ब्राजिलिया|Brasília|S|रियाल|Real
अर्जेन्टिना|Argentina|ब्युनस आयर्स|Buenos Aires|S|-|-
चिली|Chile|सान्टियागो|Santiago|S|-|-
पेरु|Peru|लिमा|Lima|S|सोल|Sol
कोलम्बिया|Colombia|बोगोटा|Bogotá|S|-|-
भेनेजुएला|Venezuela|काराकस|Caracas|S|-|-
इक्वेडर|Ecuador|क्विटो|Quito|S|-|-
उरुग्वे|Uruguay|मोन्टेभिडियो|Montevideo|S|-|-
पाराग्वे|Paraguay|असुन्सियन|Asunción|S|ग्वारानी|Guarani
गुयाना|Guyana|जर्जटाउन|Georgetown|S|-|-
सुरिनाम|Suriname|पारामारिबो|Paramaribo|S|-|-
अस्ट्रेलिया|Australia|क्यानबेरा|Canberra|O|-|-
न्युजिल्यान्ड|New Zealand|वेलिङ्टन|Wellington|O|-|-
फिजी|Fiji|सुभा|Suva|O|-|-
पपुवा न्युगिनी|Papua New Guinea|पोर्ट मोर्सबी|Port Moresby|O|किना|Kina
सामोआ|Samoa|आपिया|Apia|O|-|-
टोङ्गा|Tonga|नुकुआलोफा|Nukuʻalofa|O|-|-
भानुआटु|Vanuatu|पोर्ट भिला|Port Vila|O|-|-
सोलोमन टापु|the Solomon Islands|होनियारा|Honiara|O|-|-
''';

const gkContinents = {
  'A': ('एसिया', 'Asia'),
  'E': ('युरोप', 'Europe'),
  'F': ('अफ्रिका', 'Africa'),
  'N': ('उत्तर अमेरिका', 'North America'),
  'S': ('दक्षिण अमेरिका', 'South America'),
  'O': ('ओसिनिया', 'Oceania'),
};

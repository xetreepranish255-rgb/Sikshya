// Braces are needed where a file name starts with a letter or digit.
// ignore_for_file: unnecessary_brace_in_string_interps

import 'models.dart';

/// Official textbooks of the Curriculum Development Centre, Government of Nepal.
/// We only link to the files on the government server. The books are its copyright,
/// so never copy a PDF into this app or repository.
/// Every file was opened and its class, subject and page count read on 31 December 2026.
/// List of current editions: https://moecdc.gov.np/category/textbook--g-/
const _server = 'https://giwmscdnone.gov.np/media/pdf_upload/';

const textbooks = <Textbook>[
  Textbook(
    grade: 8,
    subject: 'Science',
    inNepali: true,
    pages: 336,
    url: '${_server}%E0%A4%B5%E0%A4%BF%E0%A4%9C%E0%A5%8D%E0%A4%9E%E0%A4%BE%E0%A4%A8%20%E0%A4%A4%E0%A4%A5%E0%A4%BE%20%E0%A4%AA%E0%A5%8D%E0%A4%B0%E0%A4%B5%E0%A4%BF%E0%A4%A7%E0%A4%BF%20%E0%A4%95%E0%A4%95%E0%A5%8D%E0%A4%B7%E0%A4%BE%20-%E0%A5%AE%20(%E0%A4%96)%20%E0%A4%A8%E0%A5%87%E0%A4%AA%E0%A4%BE%E0%A4%B2%E0%A5%80%20%E0%A4%B8%E0%A4%82%E0%A4%B8%E0%A5%8D%E0%A4%95%E0%A4%B0%E0%A4%A3_piy57pg.pdf',
  ),
  Textbook(
    grade: 8,
    subject: 'Science',
    inNepali: false,
    pages: 337,
    url: '${_server}%E0%A4%B5%E0%A4%BF%E0%A4%9C%E0%A5%8D%E0%A4%9E%E0%A4%BE%E0%A4%A8%20%E0%A4%A4%E0%A4%A5%E0%A4%BE%20%E0%A4%AA%E0%A5%8D%E0%A4%B0%E0%A4%B5%E0%A4%BF%E0%A4%A7%E0%A4%BF%20(%E0%A4%85%E0%A4%99%E0%A5%8D%E0%A4%97%E0%A5%8D%E0%A4%B0%E0%A5%87%E0%A4%9C%E0%A5%80%20%E0%A4%85%E0%A4%A8%E0%A5%81%E0%A4%B5%E0%A4%BE%E0%A4%A6)%20%E0%A4%95%E0%A4%95%E0%A5%8D%E0%A4%B7%E0%A4%BE%20%E0%A5%AE%20(%E0%A4%95)_a3cai6y.pdf',
  ),
  Textbook(
    grade: 8,
    subject: 'Mathematics',
    inNepali: true,
    pages: 334,
    url: '${_server}%E0%A4%97%E0%A4%A3%E0%A4%BF%E0%A4%A4%20%E0%A4%95%E0%A4%95%E0%A5%8D%E0%A4%B7%E0%A4%BE%20-%20%E0%A5%AE%20(%E0%A4%A8%E0%A5%87%E0%A4%AA%E0%A4%BE%E0%A4%B2%E0%A5%80%20%E0%A4%B8%E0%A4%82%E0%A4%B8%E0%A5%8D%E0%A4%95%E0%A4%B0%E0%A4%A3)_zwpacgp.pdf',
  ),
  Textbook(
    grade: 8,
    subject: 'Mathematics',
    inNepali: false,
    pages: 342,
    url: '${_server}%E0%A4%97%E0%A4%A3%E0%A4%BF%E0%A4%A4%20(%E0%A4%85%E0%A4%82%E0%A4%97%E0%A5%8D%E0%A4%B0%E0%A4%9C%E0%A5%80%20%E0%A4%85%E0%A4%A8%E0%A5%81%E0%A4%B5%E0%A4%BE%E0%A4%A6)%20%E0%A4%95%E0%A4%95%E0%A5%8D%E0%A4%B7%E0%A4%BE%20%E0%A5%AE_slnsxcm.pdf',
  ),
  Textbook(
    grade: 8,
    subject: 'Social Studies',
    inNepali: true,
    pages: 210,
    url: '${_server}3.%20Reduced-Class%208%20Social%20study%20final_nl4c3bh.pdf',
  ),
  Textbook(
    grade: 8,
    subject: 'Nepali',
    inNepali: true,
    pages: 204,
    url: '${_server}2.%20Reduced-class%208%20nepali%20final_ahsi1f6.pdf',
  ),
  Textbook(
    grade: 8,
    subject: 'English',
    inNepali: false,
    pages: 262,
    url: '${_server}1.%20Reduced-class%208%20English%20final_vfiq0xm.pdf',
  ),
  Textbook(
    grade: 9,
    subject: 'Science',
    inNepali: true,
    pages: 306,
    url: '${_server}class%209%20Science%20final%202082_4echm3f.pdf',
  ),
  Textbook(
    grade: 9,
    subject: 'Science',
    inNepali: false,
    pages: 302,
    url: '${_server}Science%20and%20Technology%20Grade%20-9%20(English%20Translation)_v0nphvf.pdf',
  ),
  Textbook(
    grade: 9,
    subject: 'Mathematics',
    inNepali: true,
    pages: 384,
    url: '${_server}Maths%20Grade%20-9%20(Nepali)_ssdrrmo.pdf',
  ),
  Textbook(
    grade: 9,
    subject: 'Mathematics',
    inNepali: false,
    pages: 384,
    url: '${_server}Mathematics%20Grade%209%20(English%20Translation)%20Part%201_lnvm4wp.pdf',
  ),
  Textbook(
    grade: 9,
    subject: 'Social Studies',
    inNepali: true,
    pages: 260,
    url: '${_server}%E0%A4%B8%E0%A4%BE%E0%A4%AE%E0%A4%BE%E0%A4%9C%E0%A4%BF%E0%A4%95%20%E0%A4%85%E0%A4%A7%E0%A5%8D%E0%A4%AF%E0%A4%AF%E0%A4%A8%20-%20%E0%A4%95%E0%A4%95%E0%A5%8D%E0%A4%B7%E0%A4%BE%209_gdt0ily.pdf',
  ),
  Textbook(
    grade: 9,
    subject: 'Nepali',
    inNepali: true,
    pages: 180,
    url: '${_server}6.Reduced-class%209%20Nepali_1tgrnzq.pdf',
  ),
  Textbook(
    grade: 9,
    subject: 'English',
    inNepali: false,
    pages: 248,
    url: '${_server}class%209%20English%20final_kfmalm2.pdf',
  ),
  Textbook(
    grade: 10,
    subject: 'Science',
    inNepali: true,
    pages: 464,
    url: '${_server}2.%20Reduced-class%2010%20science%20Final%2011.2.2025_zbgnya7.pdf',
  ),
  Textbook(
    grade: 10,
    subject: 'Science',
    inNepali: false,
    pages: 465,
    url: '${_server}%E0%A4%B5%E0%A4%BF%E0%A4%9C%E0%A5%8D%E0%A4%9E%E0%A4%BE%E0%A4%A8%20%E0%A4%A4%E0%A4%A5%E0%A4%BE%20%E0%A4%AA%E0%A5%8D%E0%A4%B0%E0%A4%B5%E0%A4%BF%E0%A4%A7%E0%A4%BF%20(%E0%A4%85%E0%A4%82%E0%A4%97%E0%A5%8D%E0%A4%B0%E0%A5%87%E0%A4%9C%E0%A5%80%20%E0%A4%85%E0%A4%A8%E0%A5%81%E0%A4%B5%E0%A4%BE%E0%A4%A6)%20%E0%A4%95%E0%A4%95%E0%A5%8D%E0%A4%B7%E0%A4%BE%20%E0%A5%A7%E0%A5%A6_wuwdjba.pdf',
  ),
  Textbook(
    grade: 10,
    subject: 'Mathematics',
    inNepali: true,
    pages: 312,
    url: '${_server}%E0%A4%97%E0%A4%A3%E0%A4%BF%E0%A4%A4%20%E0%A4%95%E0%A4%95%E0%A5%8D%E0%A4%B7%E0%A4%BE%20-%20%E0%A5%A7%E0%A5%A6_ncrmipa.pdf',
  ),
  Textbook(
    grade: 10,
    subject: 'Mathematics',
    inNepali: false,
    pages: 310,
    url: '${_server}%E0%A4%97%E0%A4%A3%E0%A4%BF%E0%A4%A4%20%E0%A4%95%E0%A4%95%E0%A5%8D%E0%A4%B7%E0%A4%BE%20%E0%A5%A7%E0%A5%A6%20(%E0%A4%85%E0%A4%82%E0%A4%97%E0%A5%8D%E0%A4%B0%E0%A5%87%E0%A4%9C%E0%A5%80%20%E0%A4%85%E0%A4%A8%E0%A5%81%E0%A4%B5%E0%A4%BE%E0%A4%A6)_ehg7se9.pdf',
  ),
  Textbook(
    grade: 10,
    subject: 'Social Studies',
    inNepali: true,
    pages: 316,
    url: '${_server}1.%20Reduced-class%2010%20Samajik%20Final%202082.5.5_uymulzg.pdf',
  ),
  Textbook(
    grade: 10,
    subject: 'Nepali',
    inNepali: true,
    pages: 254,
    url: '${_server}class%2010%20Nepali%20Final_kjvwvtg.pdf',
  ),
  Textbook(
    grade: 10,
    subject: 'English',
    inNepali: false,
    pages: 312,
    url: '${_server}9.Reduced-class%2010%20English%20Final_hsjc8bm.pdf',
  ),
];

List<Textbook> textbooksFor(int grade, String subject) =>
    [for (final b in textbooks) if (b.grade == grade && b.subject == subject) b];

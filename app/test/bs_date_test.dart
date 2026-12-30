import 'package:flutter_test/flutter_test.dart';
import 'package:shiksha_setu/core/bs_date.dart';
import 'package:shiksha_setu/core/strings.dart';
import 'package:shiksha_setu/data/models.dart';

void main() {
  test('published dates of BS 2083 convert correctly', () {
    expect(BsDate.fromAd(DateTime(2026, 4, 14)), const BsDate(2083, 1, 1));
    expect(BsDate.fromAd(DateTime(2026, 5, 29)), const BsDate(2083, 2, 15));
    expect(BsDate.fromAd(DateTime(2026, 12, 16)), const BsDate(2083, 9, 1));
    expect(BsDate.fromAd(DateTime(2027, 1, 15)), const BsDate(2083, 10, 1));
    expect(BsDate.fromAd(DateTime(2027, 4, 13)), const BsDate(2083, 12, 30));
  });

  test('every day of the year converts there and back', () {
    for (var i = 0; i < 365; i++) {
      final day = DateTime.utc(2026, 4, 14).add(Duration(days: i));
      expect(BsDate.fromAd(day)!.toAd(), day);
    }
  });

  test('unknown years fall back to the Gregorian date, not a guess', () {
    expect(BsDate.fromAd(DateTime(2026, 4, 13)), isNull);
    expect(BsDate.fromAd(DateTime(2027, 4, 14)), isNull);
    expect(const S(true).mainDate(DateTime(2027, 4, 14)), 'Wednesday, 14 April 2027');
  });

  test('dates read naturally in both languages', () {
    final day = DateTime.utc(2026, 12, 30);
    expect(const S(true).mainDate(day), 'बुधबार, १५ पुस २०८३');
    expect(const S(false).mainDate(day), 'Wednesday, 15 Poush 2083');
  });

  test('Nepal time is used wherever the phone is', () {
    // 18:30 UTC is already 00:15 the next day in Nepal.
    expect(nepalTime(DateTime.utc(2026, 12, 29, 18, 30)).day, 30);
  });

  test('digits convert both ways', () {
    expect(toAsciiDigits('९८०१२३४५६७'), '9801234567');
    expect(toNepaliDigits('Room 7'), 'Room ७');
  });

  test('a class is current from its first minute until its last', () {
    const p = ClassPeriod(
        startMinute: 660, endMinute: 705, subject: '', subjectNe: '', grade: 9, section: 'A', room: '');
    expect(p.stateAt(DateTime.utc(2026, 1, 1, 10, 59)), PeriodState.upcoming);
    expect(p.stateAt(DateTime.utc(2026, 1, 1, 11, 0)), PeriodState.now);
    expect(p.stateAt(DateTime.utc(2026, 1, 1, 11, 45)), PeriodState.finished);
  });
}

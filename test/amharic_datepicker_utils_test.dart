// Port of amharic-datepicker-utils/tests/index.test.cjs, plus Dart-specific
// checks for the typed API.
import 'package:amharic_datepicker_utils/amharic_datepicker_utils.dart';
import 'package:test/test.dart';

void main() {
  test('Core Date Conversions - 3-argument & overloaded calls', () {
    expect(toEthiopian(2023, 9, 12), const EthDate(2016, 1, 1));
    expect(toEthiopian(DateTime(2023, 9, 12)), const EthDate(2016, 1, 1));
    expect(toEthiopian('2023-09-12'), const EthDate(2016, 1, 1));
    expect(toEthiopian(const GregDate(2023, 9, 12)), const EthDate(2016, 1, 1));
    expect(toGregorian(const EthDate(2016, 1, 1)), const GregDate(2023, 9, 12));
    expect(toGregorian(2016, 1, 1), const GregDate(2023, 9, 12));
  });

  test('toGregorianDate returns a DateTime', () {
    final d = toGregorianDate(2017, 2, 27, 8, 30);
    expect(d.year, 2024);
    expect(d.month, 11);
    expect(d.day, 6);
    expect(d.hour, 8);
    expect(d.minute, 30);
    expect(d.isUtc, isFalse);

    final withEthTime = toGregorianDate(
        const EthDateTime(2017, 2, 27, hour: 2, minute: 30, ampm: EthAMPM.day));
    expect(withEthTime.hour, 8);
    expect(withEthTime.minute, 30);
  });

  test('Leap Year & Pagume Transitions', () {
    expect(isEthiopianLeapYear(2015), isTrue);
    expect(getDaysInMonth(2015, 13), 6);
    expect(isEthiopianLeapYear(2016), isFalse);
    expect(getDaysInMonth(2016, 13), 5);
    expect(getDaysInMonth(2016, 14), 0);

    expect(toEthiopian(2023, 9, 11), const EthDate(2015, 13, 6));
    expect(toGregorian(2015, 13, 6), const GregDate(2023, 9, 11));
    expect(toEthiopian(2023, 9, 12), const EthDate(2016, 1, 1));
    expect(toEthiopian(2024, 9, 10), const EthDate(2016, 13, 5));
    expect(toEthiopian(2024, 9, 11), const EthDate(2017, 1, 1));
  });

  test('Continuous 10,000-Day Roundtrip Consistency', () {
    var current = DateTime.utc(1990, 1, 1);
    for (var i = 0; i < 10000; i++) {
      final eth = toEthiopian(current.year, current.month, current.day);
      final back = toGregorian(eth.year, eth.month, eth.day);
      expect(back, GregDate(current.year, current.month, current.day));
      current = current.add(const Duration(days: 1));
    }
  });

  test('JDN round-trips and negative years', () {
    expect(gregToJDN(2000, 1, 1), 2451545);
    expect(jdnToGreg(2451545), const GregDate(2000, 1, 1));
    expect(ethToJDN(1, 1, 1), jdEpochOffsetAmeteMihret + 1);
    expect(jdnToEth(jdEpochOffsetAmeteMihret + 1), const EthDate(1, 1, 1));
    for (final jdn in [1000000, 1724221, 1800000, 2299161, 2460000]) {
      final e = jdnToEth(jdn);
      expect(ethToJDN(e.year, e.month, e.day), jdn);
      final g = jdnToGreg(jdn);
      expect(gregToJDN(g.year, g.month, g.day), jdn);
    }
  });

  test('Day of Week & Day Names', () {
    expect(getDayOfWeek(2016, 1, 1), 2);
    expect(getDayOfWeek(const EthDate(2016, 1, 1)), 2);
    expect(getFirstDayOfMonth(2016, 1), 2);
    expect(getEthDayName((2016, 1, 1)), 'ማክሰኞ');
    expect(getEthDayName((2016, 1, 1), locale: EthLocale.en), 'Maksegno');
    expect(
        getEthDayName(const EthDate(2016, 1, 1),
            locale: EthLocale.en, short: true),
        'Mak');
    expect(getEthDayName(const EthDate(2016, 1, 1), short: true), 'ማክ');
  });

  test("Ge'ez Numeral Conversions", () {
    expect(toGeez(1), '፩');
    expect(toGeez(7), '፯');
    expect(toGeez(10), '፲');
    expect(toGeez(15), '፲፭');
    expect(toGeez(27), '፳፯');
    expect(toGeez(100), '፻');
    expect(toGeez(2017), '፳፻፲፯');
    expect(toGeez(2026), '፳፻፳፮');
    expect(toGeez(0), '0');
    expect(toGeez(-5), '-5');

    expect(fromGeez('፩'), 1);
    expect(fromGeez('፳፯'), 27);
    expect(fromGeez('፻'), 100);
    expect(fromGeez('፳፻፲፯'), 2017);
    expect(fromGeez(''), 0);
  });

  test('Date Arithmetic & Comparisons', () {
    const d = EthDate(2017, 2, 25);
    final plus5 = addDays(d, 5);
    expect(plus5, const EthDate(2017, 2, 30));
    final plus6 = addDays(d, 6);
    expect(plus6, const EthDate(2017, 3, 1));
    expect(subDays(plus5, 5), d);

    expect(diffDays(plus6, d), 6);
    expect(diffDays(d, plus6), -6);

    expect(compareEthDates(d, plus5), -1);
    expect(compareEthDates(plus5, d), 1);
    expect(compareEthDates(d, d), 0);
    expect(isBeforeEthDate(d, plus5), isTrue);
    expect(isAfterEthDate(plus5, d), isTrue);
    expect(isSameEthDate(d, const EthDate(2017, 2, 25)), isTrue);

    expect(addMonths(d, 2), const EthDate(2017, 4, 25));
    expect(addYears(d, 1), const EthDate(2018, 2, 25));

    // Extra: wrapping across Pagume and clamping the day.
    expect(
        addMonths(const EthDate(2016, 12, 30), 1), const EthDate(2016, 13, 5));
    expect(
        addMonths(const EthDate(2016, 1, 10), -1), const EthDate(2015, 13, 6));
    expect(subMonths(const EthDate(2017, 1, 1), 13), const EthDate(2016, 1, 1));
    expect(addYears(const EthDate(2015, 13, 6), 1), const EthDate(2016, 13, 5));
    expect(subYears(const EthDate(2017, 5, 5), 2), const EthDate(2015, 5, 5));
  });

  test('Date Validation', () {
    expect(isValidEthDate(2017, 1, 1), isTrue);
    expect(isValidEthDate(2017, 1, 30), isTrue);
    expect(isValidEthDate(2017, 1, 31), isFalse);
    expect(isValidEthDate(2017, 14, 1), isFalse);
    expect(isValidEthDate(2016, 13, 5), isTrue);
    expect(isValidEthDate(2016, 13, 6), isFalse);
    expect(isValidEthDate(2015, 13, 6), isTrue);
    expect(isValidEthDate(const EthDate(2015, 13, 6)), isTrue);
    expect(isValidEthDate(2017), isFalse);
  });

  test('parseEthiopianDate', () {
    expect(parseEthiopianDate('2017-02-27'), const EthDate(2017, 2, 27));
    expect(parseEthiopianDate('27/02/2017'), const EthDate(2017, 2, 27));
    expect(parseEthiopianDate('2017/02/27'), const EthDate(2017, 2, 27));
    expect(parseEthiopianDate('ጥቅምት 27, 2017 ዓ.ም'), const EthDate(2017, 2, 27));
    expect(parseEthiopianDate('Tikimt 27 2017'), const EthDate(2017, 2, 27));
    expect(parseEthiopianDate('ጥቅምት ፳፯ ፳፻፲፯'), const EthDate(2017, 2, 27));
    expect(parseEthiopianDate('not a date'), isNull);
    expect(parseEthiopianDate(''), isNull);
    expect(parseEthiopianDate(null), isNull);
  });

  test('formatEthiopian / formatEthDate', () {
    const d = EthDateTime(2017, 2, 27, hour: 3, minute: 30, ampm: EthAMPM.day);

    expect(formatEthiopian(d, 'iso'), '2017-02-27');
    expect(formatEthiopian(d, 'short'), '27/02/2017');
    expect(formatEthiopian(d, 'medium'), 'ጥቅምት 27, 2017');
    expect(formatEthiopian(d, 'long'), 'ጥቅምት 27, 2017 ዓ.ም');
    expect(formatEthiopian(d, 'full'), 'ረቡዕ፣ ጥቅምት 27 ቀን 2017 ዓ.ም');
    expect(formatEthiopian(d, 'geez'), 'ጥቅምት ፳፯ ቀን ፳፻፲፯ ዓ.ም');

    const en = FormatOptions(locale: EthLocale.en);
    expect(formatEthiopian(d, 'long', en), 'Tikimt 27, 2017 A.M.');
    expect(formatEthiopian(d, 'full', en), 'Rebue, Tikimt 27, 2017 A.M.');

    expect(formatEthiopian(d, 'dddd [date:] MMMM D (a h:mm)'),
        'ረቡዕ date: ጥቅምት 27 (ጠዋት 3:30)');

    expect(formatEthDate(d, 'iso'), '2017-02-27');

    // Extra: options.format, default pattern, Ge'ez output, strings.
    expect(formatEthiopian(d, null, const FormatOptions(format: 'iso')),
        '2017-02-27');
    expect(formatEthiopian(const EthDate(2017, 2, 27)), 'ጥቅምት 27, 2017 ዓ.ም');
    expect(
        formatEthiopian(d, 'D MMMM YYYY', const FormatOptions(useGeez: true)),
        '፳፯ ጥቅምት ፳፻፲፯');
    expect(formatEthiopian('2017-02-27', 'MMM YY'), 'ጥቅም 17');
    expect(formatEthiopian('garbage', 'iso'), 'garbage');
    expect(formatEthiopian(d, 'A hh:mm:ss'), 'ቀን 03:30:00');
  });

  test('Configurable getEthTimePeriod (all 8 Amharic periods)', () {
    final expected = {
      0: 'እኩለ ሌሊት', 1: 'ሌሊት', 3: 'ሌሊት', 4: 'ሌሊት', 5: 'ንጋት', 6: 'ጠዋት', //
      8: 'ጠዋት', 11: 'ጠዋት', 12: 'ከሰዓት', 14: 'ከሰዓት', 16: 'ከሰዓት',
      17: 'ወደ ማታ', 18: 'ምሽት', 19: 'ምሽት', 20: 'ምሽት', 21: 'ማታ', 23: 'ማታ',
    };
    expected.forEach((hour, label) {
      expect(getEthTimePeriod(hour).label, label, reason: 'hour $hour');
    });

    expect(
        formatEthiopian(DateTime(2024, 11, 6, 0, 15), 'time'), 'እኩለ ሌሊት 6:15');
    expect(formatEthiopian(DateTime(2024, 11, 6, 5, 30), 'time'), 'ንጋት 11:30');
    expect(formatEthiopian(DateTime(2024, 11, 6, 14, 30), 'time'), 'ከሰዓት 8:30');
    expect(
        formatEthiopian(DateTime(2024, 11, 6, 17, 15), 'time'), 'ወደ ማታ 11:15');
    expect(formatEthiopian(DateTime(2024, 11, 6, 22, 0), 'time'), 'ማታ 4:00');

    const custom = EthTimePeriodConfig(
        morningStart: 5, afternoonStart: 11, eveningStart: 17, nightStart: 21);
    expect(getEthTimePeriod(5, custom), EthTimePeriod.morning);
    expect(getEthTimePeriod(11, custom), EthTimePeriod.afternoon);
    expect(getEthTimePeriod(17, custom), EthTimePeriod.evening);
    expect(getEthTimePeriod(22, custom), EthTimePeriod.night);
  });

  test("Ge'ez numerals round-trip at every magnitude", () {
    expect(fromGeez('፻፼'), 1000000);
    expect(fromGeez('፼፼'), 100000000);
    for (final n in [
      1, 9, 10, 99, 100, 101, 999, 1000, 2017, 9999, 10000, 10100, 20000, //
      123456, 1000000, 1234567, 100000000,
    ]) {
      expect(fromGeez(toGeez(n)), n, reason: 'round-trip failed for $n');
    }
  });

  test('toEthiopian reads date-only ISO strings as local days (no UTC shift)',
      () {
    // Run with TZ=America/New_York to exercise the west-of-UTC case.
    expect(toEthiopian('2023-09-12'), const EthDate(2016, 1, 1));
    expect(toEthiopian('2024-11-06'), const EthDate(2017, 2, 27));
    expect(toEthiopian('2024/11/06'), const EthDate(2017, 2, 27));
    expect(() => toEthiopian('nope'), throwsArgumentError);
  });

  test('Ethiopian and Gregorian clocks', () {
    expect(toEthiopianTime(7, 30), const EthTime(1, 30, EthAMPM.day));
    expect(toEthiopianTime(18, 0), const EthTime(12, 0, EthAMPM.night));
    expect(toEthiopianTime(0, 5), const EthTime(6, 5, EthAMPM.night));
    expect(toGregorianTime(6, 0, EthAMPM.night), const GregTime(0, 0));
    expect(toGregorianTime(12, 0, EthAMPM.day), const GregTime(6, 0));
    expect(toGregorianTime(11, 30, EthTimePeriod.dawn), const GregTime(5, 30));
    expect(toGregorianTime(8, 30, EthTimePeriod.afternoon),
        const GregTime(14, 30));
    for (var h = 0; h < 24; h++) {
      final e = toEthiopianTime(h, 0);
      expect(toGregorianTime(e.hour, e.minute, e.ampm).hour, h);
      final g = toGregorianTime12h(h);
      expect(toGregorianTime24h(g.hour, g.ampm), h);
    }
    expect(toGregorianTime12h(0), const GregHour12(12, GregAMPM.am));
    expect(toGregorianTime12h(13), const GregHour12(1, GregAMPM.pm));
    expect(EthAMPM.tryParse('ማታ'), EthAMPM.night);
    expect(EthTimePeriod.tryParse('ወደ ማታ'), EthTimePeriod.dusk);
    expect(GregAMPM.tryParse('pm'), GregAMPM.pm);
  });

  test('Gregorian helpers and name lists', () {
    expect(getGregDaysInMonth(2024, 2), 29);
    expect(getGregDaysInMonth(2023, 2), 28);
    expect(getGregDaysInMonth(2024, 12), 31);
    expect(getGregFirstDayOfMonth(2024, 11), 5); // Nov 1, 2024 was a Friday
    expect(ethMonths, hasLength(13));
    expect(ethMonthsEn, hasLength(13));
    expect(ethMonthsShort, hasLength(13));
    expect(ethDays, hasLength(7));
    expect(gregMonths, hasLength(12));
    expect(ethTimePeriods.map((p) => p.label).toList(),
        ['ንጋት', 'ጠዋት', 'ከሰዓት', 'ወደ ማታ', 'ምሽት', 'ማታ', 'ሌሊት', 'እኩለ ሌሊት']);
    expect(ethAMPMs.map((p) => p.label).toList(), ['ቀን', 'ማታ']);
    expect(gregAMPMs.map((p) => p.label).toList(), ['AM', 'PM']);
  });
}

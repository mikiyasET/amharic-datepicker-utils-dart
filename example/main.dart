import 'package:amharic_datepicker_utils/amharic_datepicker_utils.dart';

void main() {
  // Calendar conversion
  final eth = toEthiopian(2024, 11, 6); // EthDate(2017, 2, 27)
  print(eth);
  print(toEthiopian(DateTime.now()));
  print(toEthiopian('2023-09-12')); // EthDate(2016, 1, 1)
  print(toGregorian(2016, 1, 1)); // GregDate(2023, 9, 12)
  print(toGregorianDate(2017, 2, 27, 8, 30)); // 2024-11-06 08:30 (local)

  // Leap years and Pagume
  print(isEthiopianLeapYear(2015)); // true
  print(getDaysInMonth(2015, 13)); // 6

  // Ethiopian clock
  final t = toEthiopianTime(7, 30);
  print('${t.hour}:${t.minute} ${t.ampm.label}'); // 1:30 ቀን
  print(toGregorianTime(6, 0, EthAMPM.night)); // GregTime(0:0)
  print(getEthTimePeriod(14).label); // ከሰዓት

  // Ge'ez numerals
  print(toGeez(2017)); // ፳፻፲፯
  print(fromGeez('፳፻፲፯')); // 2017

  // Formatting and parsing
  const d = EthDateTime(2017, 2, 27, hour: 3, minute: 30, ampm: EthAMPM.day);
  print(formatEthiopian(d, 'full')); // ረቡዕ፣ ጥቅምት 27 ቀን 2017 ዓ.ም
  print(formatEthiopian(d, 'full', const FormatOptions(locale: EthLocale.en)));
  print(formatEthiopian(d, 'geez')); // ጥቅምት ፳፯ ቀን ፳፻፲፯ ዓ.ም
  print(formatEthiopian(d, 'dddd [date:] MMMM D (a h:mm)'));
  print(parseEthiopianDate('ጥቅምት ፳፯ ፳፻፲፯')); // EthDate(2017, 2, 27)

  // Date math
  print(addDays(eth, 10)); // EthDate(2017, 3, 7)
  print(addMonths(const EthDate(2016, 12, 30), 1)); // EthDate(2016, 13, 5)
  print(diffDays(const EthDate(2017, 3, 1), eth)); // 4
  print(getEthDayName(eth, locale: EthLocale.en)); // Rebue
}

/// Names and constants for the Ethiopian and Gregorian calendars.
library;

import 'types.dart';

/// Julian Day Number of the day before 1 Meskerem 1 (Amete Mihret epoch).
///
/// The JavaScript package calls this `JD_EPOCH_OFFSET_AMETE_MIHRET`.
const int jdEpochOffsetAmeteMihret = 1724220;

/// The 13 Ethiopian month names in Amharic, Meskerem first.
const List<String> ethMonths = [
  'መስከረም', 'ጥቅምት', 'ኅዳር', 'ታኅሣሥ', 'ጥር', 'የካቲት', //
  'መጋቢት', 'ሚያዝያ', 'ግንቦት', 'ሰኔ', 'ሐምሌ', 'ነሐሴ', 'ጳጉሜ',
];

/// The 13 Ethiopian month names, transliterated.
const List<String> ethMonthsEn = [
  'Meskerem', 'Tikimt', 'Hidar', 'Tahsas', 'Tir', 'Yekatit', //
  'Megabit', 'Miyazya', 'Ginbot', 'Sene', 'Hamle', 'Nehase', 'Pagume',
];

/// Short Amharic month names.
const List<String> ethMonthsShort = [
  'መስከ', 'ጥቅም', 'ኅዳር', 'ታኅሣ', 'ጥር', 'የካ', //
  'መጋ', 'ሚያ', 'ግን', 'ሰኔ', 'ሐም', 'ነሐ', 'ጳጉ',
];

/// Amharic weekday names, Sunday (እሑድ) first.
const List<String> ethDays = [
  'እሑድ', 'ሰኞ', 'ማክሰኞ', 'ረቡዕ', 'ሐሙስ', 'ዓርብ', 'ቅዳሜ', //
];

/// Transliterated weekday names, Sunday (Ehud) first.
const List<String> ethDaysEn = [
  'Ehud', 'Segno', 'Maksegno', 'Rebue', 'Hamus', 'Arb', 'Kidame', //
];

/// Short Amharic weekday names, Sunday first.
const List<String> ethDaysShort = [
  'እሑ', 'ሰኞ', 'ማክ', 'ረቡ', 'ሐሙ', 'ዓር', 'ቅዳ', //
];

/// The two halves of the Ethiopian clock: `[EthAMPM.day, EthAMPM.night]`.
const List<EthAMPM> ethAMPMs = EthAMPM.values;

/// The eight time-of-day periods, in the same order as the JavaScript
/// package's `ethTimePeriods`.
const List<EthTimePeriod> ethTimePeriods = EthTimePeriod.values;

/// Gregorian month names, January first.
const List<String> gregMonths = [
  'January', 'February', 'March', 'April', 'May', 'June', //
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// Gregorian weekday names, Sunday first.
const List<String> gregDays = [
  'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', //
  'Saturday',
];

/// `[GregAMPM.am, GregAMPM.pm]`.
const List<GregAMPM> gregAMPMs = GregAMPM.values;

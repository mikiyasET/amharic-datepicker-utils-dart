# Changelog

All notable changes to the `amharic_datepicker_utils` Dart package are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versions follow [Semantic Versioning](https://semver.org/).
Version numbers are kept in step with the JavaScript package `amharic-datepicker-utils`.

Add new entries under **[Unreleased]** as you make changes.

## [Unreleased]

## [1.1.4] - 2026-12-13

### Changed
- The package has its own repository, [mikiyasET/amharic-datepicker-utils-dart](https://github.com/mikiyasET/amharic-datepicker-utils-dart), and is published by the verified publisher codeabay.com.

## [1.1.3] - 2026-12-11

### Added
- First Dart release, with the same features as `amharic-datepicker-utils` 1.1.3 for JavaScript.
- Ethiopian ↔ Gregorian conversion through Julian Day Numbers (`gregToJDN`, `jdnToGreg`, `ethToJDN`, `jdnToEth`, `jdEpochOffsetAmeteMihret`).
- `toEthiopian` accepts three ints, a `GregDate`, a `DateTime` or a string. Date-only ISO strings (`2023-09-12`) are read as that calendar day in every time zone.
- `toGregorian` (ints or `EthDate`) and `toGregorianDate` (returns a local `DateTime`, with Ethiopian clock times converted).
- Leap years and Pagume: `isEthiopianLeapYear`, `getDaysInMonth`, `isValidEthDate`.
- Weekdays: `getDayOfWeek`, `getFirstDayOfMonth`, `getEthDayName`.
- Ethiopian clock: `EthAMPM` (ቀን / ማታ), `toEthiopianTime`, `toGregorianTime`, and the eight display periods `EthTimePeriod` with `getEthTimePeriod` and `EthTimePeriodConfig`.
- Gregorian helpers: `toGregorianTime12h`, `toGregorianTime24h`, `getGregDaysInMonth`, `getGregFirstDayOfMonth`.
- Ge'ez numerals: `toGeez` and `fromGeez`, including nested myriads (፻፼, ፼፼).
- `formatEthiopian` / `formatEthDate` with presets (`full`, `long`, `medium`, `short`, `iso`, `geez`, `time`, `datetime`), tokens, Amharic / English output and Ge'ez numerals; `parseEthiopianDate`.
- Date math and comparison: `addDays`, `subDays`, `addMonths`, `subMonths`, `addYears`, `subYears`, `diffDays`, `compareEthDates`, `isSameEthDate`, `isBeforeEthDate`, `isAfterEthDate`.
- Name lists: `ethMonths`, `ethMonthsEn`, `ethMonthsShort`, `ethDays`, `ethDaysEn`, `ethDaysShort`, `ethAMPMs`, `ethTimePeriods`, `gregMonths`, `gregDays`, `gregAMPMs`.

/// Ge'ez (Ethiopic) numerals.
library;

const _ones = ['', '፩', '፪', '፫', '፬', '፭', '፮', '፯', '፰', '፱'];
const _tens = ['', '፲', '፳', '፴', '፵', '፶', '፷', '፸', '፹', '፺'];

String _group(int n) => _tens[n ~/ 10] + _ones[n % 10];

/// Writes a positive integer in Ge'ez numerals: `toGeez(2017)` → `፳፻፲፯`.
///
/// ፻ is 100 and ፼ is 10 000; larger numbers nest them (`፻፼` = 1 000 000).
/// Zero and negative numbers are returned as plain digits.
String toGeez(int number) {
  if (number <= 0) return '$number';
  if (number < 100) return _group(number);

  var result = '';
  final myriads = number ~/ 10000;
  var rem = number % 10000;

  if (myriads > 0) {
    result += myriads == 1 ? '፼' : '${toGeez(myriads)}፼';
  }

  final hundreds = rem ~/ 100;
  rem = rem % 100;

  if (hundreds > 0) {
    if (hundreds == 1 && result.isEmpty) {
      result += '፻';
    } else {
      result += '${_group(hundreds)}፻';
    }
  }

  if (rem > 0) result += _group(rem);
  return result;
}

const Map<String, int> _values = {
  '፩': 1, '፪': 2, '፫': 3, '፬': 4, '፭': 5, '፮': 6, '፯': 7, '፰': 8, '፱': 9, //
  '፲': 10, '፳': 20, '፴': 30, '፵': 40, '፶': 50, '፷': 60, '፸': 70, '፹': 80,
  '፺': 90,
};

/// Reads Ge'ez numerals: `fromGeez('፳፻፲፯')` → 2017. Returns 0 for an empty
/// string. Unknown characters count as 0.
int fromGeez(String geez) {
  if (geez.isEmpty) return 0;

  // Value of a run of ones/tens digits (0–99).
  int parsePair(String part) {
    var n = 0;
    for (final ch in part.split('')) {
      n += _values[ch] ?? 0;
    }
    return n;
  }

  // Value below 10000: "[pair]፻[pair]". A bare leading ፻ means 1×100.
  int parseBelowMyriad(String part) {
    final idx = part.indexOf('፻');
    if (idx == -1) return parsePair(part);
    final hundreds = idx == 0 ? 1 : parsePair(part.substring(0, idx));
    return hundreds * 100 + parsePair(part.substring(idx + 1));
  }

  // ፼ multiplies everything before it, so "፻፼" = 100×10000 and "፼፼" = 10000².
  final segments = geez.trim().split('፼');
  var total = 0;
  for (var i = 0; i < segments.length; i++) {
    final value = parseBelowMyriad(segments[i]);
    if (i == 0) {
      total = segments.length > 1 && value == 0 ? 1 : value;
    } else {
      total = total * 10000 + value;
    }
  }
  return total;
}

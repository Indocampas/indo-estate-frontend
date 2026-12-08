String formatIndianInt(int value) {
  final negative = value < 0;
  final s = value.abs().toString();
  if (s.length <= 3) return negative ? '-$s' : s;

  final last3 = s.substring(s.length - 3);
  var rest = s.substring(0, s.length - 3);
  final groups = <String>[];
  while (rest.length > 2) {
    groups.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) groups.insert(0, rest);
  final result = '${groups.join(',')},$last3';
  return negative ? '-$result' : result;
}

String formatRupees(int value) => '₹${formatIndianInt(value)}';

String _trim(double v, int dp) {
  var s = v.toStringAsFixed(dp);
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
  return s;
}

String formatRupeesShort(int value) {
  if (value >= 10000000) return '₹${_trim(value / 10000000, 2)} Cr';
  if (value >= 100000) return '₹${_trim(value / 100000, 2)} Lakh';
  return formatRupees(value);
}

String formatDecimal(double value, int decimals) => _trim(value, decimals);

String formatArea(double squareFeet) {
  if ((squareFeet - squareFeet.roundToDouble()).abs() < 0.005) {
    return formatIndianInt(squareFeet.round());
  }
  return _trim(squareFeet, 2);
}

/// Arabic counts agree with the number, and the rule is not the English one:
/// 1 takes the singular, 2 the dual, 3 to 10 the plural, 11 to 99 the singular
/// accusative, and 100 and above the singular again. A screen that writes
/// "3 يوم" reads as a machine translation to a native speaker, so counts are
/// built here rather than by string concatenation.
library;

String arCount(
  int n, {
  required String one,
  required String two,
  required String few,
  required String many,
}) {
  final count = n.abs();
  if (count == 1) return one;
  if (count == 2) return two;
  if (count >= 3 && count <= 10) return '${_digits(count)} $few';
  if (count >= 11 && count <= 99) return '${_digits(count)} $many';
  return '${_digits(count)} $many';
}

/// A count with its unit in either language, so a screen never has to decide
/// which rule applies.
String countWithUnit(
  int n,
  String lang, {
  required String one,
  required String two,
  required String few,
  required String many,
  required String singular,
  required String plural,
}) {
  if (lang == 'ar') {
    return arCount(n, one: one, two: two, few: few, many: many);
  }
  return '${_digits(n)} ${n.abs() == 1 ? singular : plural}';
}

String _digits(int n) => n.toString();

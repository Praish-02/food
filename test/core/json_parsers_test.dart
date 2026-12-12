import 'package:flutter_test/flutter_test.dart';
import 'package:food/core/core.dart';

void main() {
  test('reads numbers that arrive as text', () {
    expect(parseDouble('20.00'), 20);
    expect(parseDouble('4.5'), 4.5);
    expect(parseDouble(' 79.50 '), 79.5);
    expect(parseDouble(12), 12);
    expect(parseDouble(-82.98), -82.98);
  });

  test('gives the fallback for anything that is not a number', () {
    for (final bad in [null, '', 'abc', '₹20', true, <int>[], 'NaN', 'Infinity']) {
      expect(parseDouble(bad), 0, reason: '$bad');
      expect(parseDouble(bad, fallback: 9), 9, reason: '$bad');
      expect(parseDoubleOrNull(bad), isNull, reason: '$bad');
    }
  });
}

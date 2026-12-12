/// Django sends money, ratings and coordinates as text, e.g. "20.00" and "4.5".
/// These helpers turn them into numbers and never crash: anything that isn't a
/// number (null, "", "abc") gives the fallback instead.
///
/// The result is for DISPLAY only. The server calculates the real prices again
/// when an order is placed.
double parseDouble(Object? value, {double fallback = 0}) =>
    parseDoubleOrNull(value) ?? fallback;

/// The same, but tells you when there is no number, e.g. a restaurant without
/// coordinates.
double? parseDoubleOrNull(Object? value) {
  final number = switch (value) {
    num() => value.toDouble(),
    String() => double.tryParse(value.trim()),
    _ => null,
  };
  // double.tryParse also accepts "NaN" and "Infinity". Those aren't prices.
  return number != null && number.isFinite ? number : null;
}

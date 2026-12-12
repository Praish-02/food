import 'package:flutter_test/flutter_test.dart';
import 'package:food/core/core.dart';

void main() {
  test('formatPrice shows paise only when there are any', () {
    expect(formatPrice(180), '₹180');
    expect(formatPrice(79.5), '₹79.50');
    expect(formatPrice(0), '₹0');
    expect(formatPrice(1200.05), '₹1200.05');
  });

  test('formatDeliveryFee', () {
    expect(formatDeliveryFee(20), '₹20 delivery');
    expect(formatDeliveryFee(0), 'Free delivery');
  });

  test('formatDeliveryTime', () {
    expect(formatDeliveryTime(20, 30), '20-30 min');
    expect(formatDeliveryTime(30, 30), '30 min');
  });

  test('rating count', () {
    expect(formatRatingCount(1), '1 rating');
    expect(formatRatingCount(210), '210 ratings');
  });
}

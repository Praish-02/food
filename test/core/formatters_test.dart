import 'package:flutter_test/flutter_test.dart';
import 'package:food/core/core.dart';

void main() {
  test('formatPrice shows paise only when there are any', () {
    expect(formatPrice(180), '₹180');
    expect(formatPrice(79.5), '₹79.50');
    expect(formatPrice(0), '₹0');
    expect(formatPrice(1200.05), '₹1200.05');
  });

  test('formatSentAt: from just now to a date', () {
    final now = DateTime(2026, 12, 17, 18, 30);
    String sent(DateTime time) => formatSentAt(time, now: now);

    expect(sent(now.subtract(const Duration(seconds: 30))), 'Just now');
    // The phone's clock a little behind the server's.
    expect(sent(now.add(const Duration(seconds: 20))), 'Just now');
    expect(sent(now.subtract(const Duration(minutes: 5))), '5 min ago');
    expect(sent(now.subtract(const Duration(hours: 3))), '3 h ago');
    expect(sent(now.subtract(const Duration(hours: 23))), '23 h ago');
    expect(sent(DateTime(2026, 12, 16, 9)), 'Yesterday');
    expect(sent(DateTime(2026, 12, 15, 21)), '15 Dec');
    expect(sent(DateTime(2025, 12, 31, 21)), '31 Dec 2025');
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

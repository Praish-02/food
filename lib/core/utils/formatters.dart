import 'package:intl/intl.dart';

import '../constants/app_strings.dart';

/// ₹180, or ₹79.50 when there are paise. Never rounds the price.
String formatPrice(double rupees) {
  final text = rupees.toStringAsFixed(2);
  return '₹${text.endsWith('.00') ? text.substring(0, text.length - 3) : text}';
}

/// "₹20 delivery" or "Free delivery".
String formatDeliveryFee(double rupees) => rupees > 0
    ? '${formatPrice(rupees)} ${AppStrings.delivery}'
    : AppStrings.freeDelivery;

/// "210 ratings" or "1 rating".
String formatRatingCount(int count) =>
    '$count ${count == 1 ? AppStrings.rating : AppStrings.ratings}';

/// "3 items" or "1 item".
String formatItemCount(int count) =>
    '$count ${count == 1 ? AppStrings.item : AppStrings.items}';

/// "+91 98765 43210" instead of "+919876543210".
String formatPhone(String phone) => phone.replaceFirstMapped(
      RegExp(r'^\+91(\d{5})(\d{5})$'),
      (match) => '+91 ${match[1]} ${match[2]}',
    );

/// "12 Dec 2026, 6:11 PM"
String formatDateTime(DateTime time) =>
    DateFormat('d MMM y, h:mm a').format(time);

/// "20-30 min", or "30 min" when both are the same.
String formatDeliveryTime(int min, int max) =>
    '${min == max ? '$max' : '$min-$max'} ${AppStrings.deliveryTime}';

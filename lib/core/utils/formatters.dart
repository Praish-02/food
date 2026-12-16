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

/// When an offer was sent: "Just now", "5 min ago", "3 h ago", "Yesterday",
/// "12 Dec", or "12 Dec 2025" from another year.
String formatSentAt(DateTime time, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final ago = current.difference(time);
  // Also when the phone's clock is a little behind the server's.
  if (ago.inMinutes < 1) return AppStrings.justNow;
  if (ago.inHours < 1) return AppStrings.minutesAgo(ago.inMinutes);
  if (ago.inHours < 24) return AppStrings.hoursAgo(ago.inHours);
  final today = DateTime(current.year, current.month, current.day);
  final day = DateTime(time.year, time.month, time.day);
  if (today.difference(day).inDays == 1) return AppStrings.yesterday;
  return DateFormat(time.year == current.year ? 'd MMM' : 'd MMM y')
      .format(time);
}

/// "20-30 min", or "30 min" when both are the same.
String formatDeliveryTime(int min, int max) =>
    '${min == max ? '$max' : '$min-$max'} ${AppStrings.deliveryTime}';

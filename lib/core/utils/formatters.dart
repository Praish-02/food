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

/// "20-30 min", or "30 min" when both are the same.
String formatDeliveryTime(int min, int max) =>
    '${min == max ? '$max' : '$min-$max'} ${AppStrings.deliveryTime}';

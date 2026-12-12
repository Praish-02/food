import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How many items are in the cart, for the number on the cart icon.
/// TODO(step4): the cart doesn't exist yet, so this is always 0. Replace it
/// with the real count when the cart is built.
final cartItemCountProvider = Provider<int>((ref) => 0);

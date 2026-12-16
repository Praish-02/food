/// The same rules as Django's, so that mistakes are shown before sending.
/// Django always checks again.
library;

/// An Indian mobile number: 10 digits, without +91.
bool isValidPhone(String text) => RegExp(r'^[6-9][0-9]{9}$').hasMatch(text);

/// 6 digits that don't start with 0.
bool isValidPincode(String text) => RegExp(r'^[1-9][0-9]{5}$').hasMatch(text);

/// Something@something.something, without spaces.
bool isValidEmail(String text) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text);

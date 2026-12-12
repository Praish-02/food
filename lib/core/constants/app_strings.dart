/// Centralized static strings used across the app.
/// Keep UI copy here to make localization easy later.
class AppStrings {
  AppStrings._();

  // ─── App ────────────────────────────────────────────────────────
  static const String appName = 'FoodDash';
  static const String appTagline = 'Delicious food, delivered fast';

  // ─── Onboarding ─────────────────────────────────────────────────
  static const String skip = 'Skip';
  static const String next = 'Next';
  static const String getStarted = 'Get Started';
  static const String onboarding1Title = 'Discover great food';
  static const String onboarding1Subtitle =
      'Browse restaurants and dishes near you, all in one place.';
  static const String onboarding2Title = 'Order in a few taps';
  static const String onboarding2Subtitle =
      'Add your favourites to the cart and check out in seconds.';
  static const String onboarding3Title = 'Fast delivery';
  static const String onboarding3Subtitle =
      'Hot food at your door, with your order tracked all the way.';

  // ─── Auth ───────────────────────────────────────────────────────
  static const String loginTitle = 'Welcome!';
  static const String loginSubtitle = 'Enter your phone number to continue';
  static const String phoneHint = 'Phone number';
  static const String sendOtp = 'Send OTP';
  static const String skipAsGuest = 'Skip / Browse as guest';
  static const String termsPrefix = 'By continuing, you agree to our ';
  static const String termsOfService = 'Terms of Service';
  static const String andText = ' and ';
  static const String privacyPolicy = 'Privacy Policy';
  static const String invalidPhone = 'Enter a valid 10-digit phone number';

  // ─── OTP ────────────────────────────────────────────────────────
  static const String otpTitle = 'Verify OTP';
  static const String otpSubtitle = 'Enter the 6-digit code sent to';
  static const String editNumber = 'Edit number';
  static const String resendOtp = 'Resend OTP';
  static const String resendIn = 'Resend in';
  static const String verifyOtp = 'Verify';
  static const String wrongOtp = 'Wrong OTP. Please try again.';
  static const String otpExpired = 'OTP expired. Please resend.';
  static const String tooManyAttempts = 'Too many attempts. Try after some time.';
  static const String otpIncomplete = 'Enter the 6-digit code';
  static const String otpResent = 'A new code has been sent';

  // ─── Profile Setup ─────────────────────────────────────────────
  static const String profileSetupTitle = 'Complete Your Profile';
  static const String profileSetupSubtitle = 'Tell us a bit about yourself';
  static const String nameHint = 'Full name';
  static const String emailHint = 'Email (optional)';
  static const String saveProfile = 'Save & Continue';
  static const String nameRequired = 'Please enter your name';
  static const String invalidEmail = 'Enter a valid email address';

  // ─── Home ───────────────────────────────────────────────────────
  static const String browsingAsGuest = 'You are browsing as a guest';
  static const String login = 'Login';
  static const String restaurantsComingSoon = 'Restaurants are coming soon';
  static const String restaurantsComingSoonSubtitle =
      'Restaurants and menus will appear here once the catalog API is ready.';
  static const String searchHint = 'Search for restaurants, dishes...';
  static const String categories = 'Categories';
  static const String popularRestaurants = 'Popular Restaurants';
  static const String seeAll = 'See all';
  static const String deliveryTime = 'min';
  static const String freeDelivery = 'Free delivery';

  // ─── Restaurant / Menu ──────────────────────────────────────────
  static const String menu = 'Menu';
  static const String addToCart = 'ADD';
  static const String viewCart = 'View Cart';
  static const String items = 'items';

  // ─── Cart ───────────────────────────────────────────────────────
  static const String cart = 'Cart';
  static const String cartEmpty = 'Your cart is empty';
  static const String cartEmptySubtitle = 'Add items from a restaurant to get started';
  static const String itemTotal = 'Item Total';
  static const String deliveryFee = 'Delivery Fee';
  static const String taxes = 'Taxes & Charges';
  static const String grandTotal = 'Grand Total';
  static const String proceedToCheckout = 'Proceed to Checkout';
  static const String replaceCartTitle = 'Replace cart items?';
  static const String replaceCartMessage =
      'Your cart contains items from another restaurant. '
      'Would you like to clear it and add items from this restaurant?';
  static const String replaceCart = 'Yes, Replace';
  static const String keepCart = 'No, Keep';

  // ─── Checkout ───────────────────────────────────────────────────
  static const String checkout = 'Checkout';
  static const String deliveryAddress = 'Delivery Address';
  static const String addAddress = 'Add Address';
  static const String changeAddress = 'Change';
  static const String orderSummary = 'Order Summary';
  static const String paymentMethod = 'Payment Method';
  static const String placeOrder = 'Place Order';
  static const String useCurrentLocation = 'Use current location';

  // ─── Profile ────────────────────────────────────────────────────
  static const String profile = 'Profile';
  static const String editProfile = 'Edit Profile';
  static const String savedAddresses = 'Saved Addresses';
  static const String logout = 'Logout';
  static const String logoutConfirmTitle = 'Logout?';
  static const String logoutConfirmMessage = 'Are you sure you want to logout?';
  static const String noEmail = 'No email added';
  static const String profileNotLoaded = "Couldn't load your profile";
  static const String confirm = 'Confirm';
  static const String cancel = 'Cancel';

  // ─── States ─────────────────────────────────────────────────────
  static const String loading = 'Loading...';
  static const String retry = 'Retry';
  static const String somethingWentWrong = 'Something went wrong';
  static const String noInternet = 'No internet connection';
  static const String noInternetSubtitle =
      'Please check your connection and try again';
  static const String timeout = 'Request timed out';
  static const String timeoutSubtitle = 'Please try again later';
  static const String unexpectedResponse =
      'The server sent an unexpected answer. Please try again.';
  static const String noResults = 'No results found';
  static const String noResultsSubtitle = 'Try a different search';
}

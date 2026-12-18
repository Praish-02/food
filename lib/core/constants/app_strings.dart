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
  static const String home = 'Home';
  static const String search = 'Search';
  static const String hello = 'Hello';
  static const String guest = 'Guest';
  static const String homeHeading = 'What would you like to eat?';

  /// The big heading on Home. The last word is in rose.
  static const String homeTitle = 'Delicious Food, Delivered Fast';
  static const String all = 'All';
  static const String useLightMode = 'Switch to light mode';
  static const String useDarkMode = 'Switch to dark mode';
  static const String recommended = 'Recommended';
  static const String popularDishes = 'Popular items';
  static const String homeEmpty = 'Nothing here yet';
  static const String homeEmptySubtitle =
      'Restaurants will appear here soon. Pull down to check again.';
  static const String delivery = 'delivery';
  static const String searchHint = 'Search for restaurants, dishes...';
  static const String categories = 'Categories';
  static const String seeAll = 'See all';
  static const String deliveryTime = 'min';
  static const String freeDelivery = 'Free delivery';

  static const String offersForYou = 'Offers for you';
  static String bannerPosition(int number, int count) =>
      'Banner $number of $count';

  // ─── Offers & news (the bell on Home) ──────────────────────────
  static const String offersAndNews = 'Offers & news';
  static const String newOffers = 'New offers';
  static const String newOffer = 'New';
  static const String noOffers = 'No offers yet';
  static const String noOffersSubtitle =
      'Offers, festival wishes and news will appear here.';
  static const String justNow = 'Just now';
  static const String yesterday = 'Yesterday';
  static String minutesAgo(int minutes) => '$minutes min ago';
  static String hoursAgo(int hours) => '$hours h ago';

  // ─── Restaurant / Menu ──────────────────────────────────────────
  static const String menu = 'Menu';
  static const String newRestaurant = 'New';
  static const String closed = 'Closed';
  static const String veg = 'Vegetarian';
  static const String nonVeg = 'Non-vegetarian';
  static const String pureVeg = 'Pure veg';
  static const String openNow = 'Open now';
  static const String clearSearch = 'Clear search';
  static const String clearFilters = 'Clear filters';
  static const String noRestaurants = 'No restaurants found';
  static const String noRestaurantsSubtitle =
      'Try another search or remove a filter.';
  static const String sort = 'Sort';
  static const String sortBy = 'Sort by';
  static const String sortStandard = 'Recommended first';
  static const String sortRating = 'Rating';
  static const String sortDeliveryTime = 'Delivery time';
  static const String sortDeliveryFee = 'Delivery fee';
  static const String sortName = 'Name';
  static const String back = 'Back';
  static const String restaurantNotFound = 'Restaurant not found';
  static const String rating = 'rating';
  static const String ratings = 'ratings';
  static const String minimumOrder = 'Minimum order';
  static const String closedMessage =
      'This restaurant is closed right now. You can look at the menu, '
      'but you can\'t order yet.';
  static const String vegOnly = 'Veg only';
  static const String menuEmpty = 'No dishes yet';
  static const String menuEmptySubtitle =
      'This restaurant hasn\'t added its menu yet.';
  static const String bestseller = 'Bestseller';
  static const String soldOut = 'Sold out';
  static const String addToCart = 'ADD';
  static const String addOne = 'Add one';
  static const String removeOne = 'Remove one';
  static const String viewCart = 'View cart';
  static const String item = 'item';
  static const String items = 'items';

  // ─── Cart ───────────────────────────────────────────────────────
  static const String cart = 'Cart';
  static const String cartEmpty = 'Your cart is empty';
  static const String cartEmptySubtitle =
      'Add dishes from a restaurant to get started.';
  static const String browseRestaurants = 'Browse restaurants';
  static const String addMoreDishes = 'Add more dishes';
  static const String remove = 'Remove';
  static const String clearCart = 'Clear cart';
  static const String clearCartTitle = 'Clear the cart?';
  static const String clearCartMessage = 'This takes out all dishes.';
  static const String pricesChanged =
      'Some prices changed since you added these dishes. '
      'You see the current prices.';
  static const String cartClosed =
      'This restaurant is closed right now. Your cart stays saved.';
  static const String cartSoldOut =
      'Remove the sold-out dishes to continue.';
  static const String cartRestaurantGone =
      'This restaurant is no longer available. Clear the cart to start again.';
  // "Add ₹40 more to reach the minimum order"
  static const String add = 'Add';
  static const String toReachMinimum = 'more to reach the minimum order';
  static const String itemTotal = 'Item total';
  static const String deliveryFee = 'Delivery fee';
  static const String free = 'Free';
  static const String taxes = 'Taxes & Charges';
  static const String grandTotal = 'Total';
  static const String proceedToCheckout = 'Proceed to Checkout';
  static const String replaceCartTitle = 'Start a new cart?';
  static const String replaceCartMessage =
      'Your cart has dishes from another restaurant. '
      'An order can only be from one restaurant at a time.';
  static const String replaceCart = 'New cart';
  static const String keepCart = 'Keep cart';

  // ─── Checkout ───────────────────────────────────────────────────
  static const String checkout = 'Checkout';
  static const String deliveryAddress = 'Delivery Address';
  static const String addAddress = 'Add Address';
  static const String changeAddress = 'Change';
  static const String orderSummary = 'Order Summary';
  static const String paymentMethod = 'Payment Method';
  static const String placeOrder = 'Place Order';
  static const String cashOnDelivery = 'Cash on delivery';
  static const String cashOnDeliveryInfo =
      'Pay the rider when your food arrives.';
  static const String useCurrentLocation = 'Use current location';

  // ─── Orders ─────────────────────────────────────────────────────
  static const String order = 'Order';
  static const String myOrders = 'My Orders';
  static const String noOrders = 'No orders yet';
  static const String noOrdersSubtitle =
      'Your orders will appear here, so you can follow them.';
  static const String orderPlaced = 'Order placed!';
  static const String orderPlacedInfo =
      'You can follow it here, or later in your profile under My Orders.';
  static const String cancelOrder = 'Cancel order';
  static const String cancelOrderTitle = 'Cancel this order?';
  static const String cancelOrderMessage =
      'This is only possible until the restaurant accepts it.';
  static const String keepOrder = 'Keep order';
  static const String orderCancelled = 'Order cancelled';
  static const String statusPlaced = 'Placed';
  static const String statusPlacedInfo =
      'Waiting for the restaurant to accept your order.';
  static const String statusAccepted = 'Accepted';
  static const String statusAcceptedInfo = 'The restaurant has your order.';
  static const String statusPreparing = 'Preparing';
  static const String statusPreparingInfo = 'Your food is being prepared.';
  static const String statusOnTheWay = 'On the way';
  static const String statusOnTheWayInfo = 'The rider is coming to you.';
  static const String statusDelivered = 'Delivered';
  static const String statusDeliveredInfo = 'Enjoy your meal!';
  static const String statusCancelled = 'Cancelled';
  static const String statusCancelledInfo = 'You don\'t have to pay anything.';
  // "The restaurant couldn't take your order. Reason: ..."
  static const String rejectedInfo =
      'The restaurant couldn\'t take your order. Reason:';
  static const String statusUnknown = 'In progress';
  static const String statusUnknownInfo =
      'Update the app to see how far your order is.';

  // ─── Profile ────────────────────────────────────────────────────
  static const String profile = 'Profile';
  static const String editProfile = 'Edit Profile';
  static const String savedAddresses = 'Saved Addresses';
  static const String logout = 'Logout';
  static const String logoutConfirmTitle = 'Logout?';
  static const String logoutConfirmMessage = 'Are you sure you want to logout?';
  static const String activitySection = 'Orders & addresses';
  static const String myOrdersSubtitle = 'Follow an order, or see past ones';
  static const String savedAddressesSubtitle = 'Where we bring your food';
  static const String moreSection = 'More';
  static const String account = 'Account';
  static const String accountSubtitle = 'Edit your profile, or delete the account';
  static const String settings = 'Settings';
  static const String settingsSubtitle = 'Notifications';
  static const String sendFeedback = 'Send Feedback';
  static const String sendFeedbackSubtitle = 'Tell us what to make better';
  static const String about = 'About';
  static const String aboutSubtitle = 'Version and licences';
  static const String darkMode = 'Dark mode';
  static const String profileNotLoaded = "Couldn't load your profile";
  static const String confirm = 'Confirm';
  static const String cancel = 'Cancel';

  // ─── Edit profile ───────────────────────────────────────────────
  static const String nameLabel = 'Name';
  static const String mobileLabel = 'Mobile number';
  static const String emailLabel = 'Email (optional)';
  static const String emailFieldHint = 'you@example.com';
  static const String phoneLocked =
      "This is the number you log in with, so it can't be changed here.";
  static const String clear = 'Clear';
  static const String updateProfile = 'Update Profile';
  static const String profileUpdated = 'Profile updated';
  static const String discardTitle = 'Discard changes?';
  static const String discardMessage = "Your changes aren't saved yet.";
  static const String discard = 'Discard';
  static const String keepEditing = 'Keep editing';

  // ─── Delete account ─────────────────────────────────────────────
  static const String deleteAccount = 'Delete Account';
  static const String deleteAccountTitle = 'Delete your account?';
  static const String deleteAccountIntro =
      "This can't be undone. When you delete your account:";
  static const List<String> deleteAccountPoints = [
    "You're logged out on every phone.",
    'Your saved addresses are deleted.',
    'Your name, email and phone number are removed.',
    'Your past orders stay in our records, without your name, address or '
        'phone number.',
    'You can sign up again later with the same number, as a new account.',
  ];
  static const String deleteAccountOpenOrder =
      'Is an order on its way? Then wait until it is delivered or cancelled.';
  static const String deleteMyAccount = 'Delete My Account';
  static const String deleteConfirmMessage =
      "Everything on this page happens right away. It can't be undone.";
  static const String accountDeleted = 'Your account is deleted.';

  // ─── Settings ───────────────────────────────────────────────────
  static const String notificationSettings = 'Notification Settings';
  static const String notificationSettingsSubtitle =
      'Order updates, offers and wishes';
  static const String orderUpdatesSetting = 'Order updates';
  static const String orderUpdatesSettingSubtitle =
      'Always on, so you know where your food is';
  static const String offersSetting = 'Offers and festival wishes';
  static const String offersSettingSubtitle =
      'Discounts, new restaurants and festival wishes';

  // ─── Feedback ───────────────────────────────────────────────────
  static const String feedbackKindTitle = 'What is it about?';
  static const String feedbackSuggestion = 'Suggestion';
  static const String feedbackProblem = 'Problem';
  static const String feedbackCompliment = 'Compliment';
  static const String feedbackOther = 'Other';
  static const String feedbackKindRequired = 'Choose what it is about';
  static const String feedbackStarsTitle = 'How do you like the app?';
  static const String optional = 'optional';
  static const String feedbackMessageTitle = 'Your message';
  static const String feedbackMessageHint =
      'What do you like, what went wrong, or what should we add?';
  static const String feedbackTooShort = 'Please write at least 10 characters.';
  static const String send = 'Send';
  static const String feedbackThanks = 'Thanks! We read every message.';

  /// For the stars: "4 out of 5".
  static String starsOutOfFive(int stars) => '$stars out of 5';

  // ─── About ──────────────────────────────────────────────────────
  static String version(String version) => 'Version $version';
  static const String licences = 'Open-source licences';
  static const String licencesSubtitle = 'The free software this app is built with';

  // ─── Addresses ──────────────────────────────────────────────────
  static const String addressHome = 'Home';
  static const String addressWork = 'Work';
  static const String addressOther = 'Other';
  static const String deliverTo = 'Deliver to';
  static const String chooseAddress = 'Choose address';
  static const String logIn = 'Log in';
  static const String loginForAddress =
      'Log in to choose where your food goes. Your cart stays saved.';
  static const String defaultAddress = 'Default';
  static const String makeDefault = 'Make default';
  static const String edit = 'Edit';
  static const String delete = 'Delete';
  static const String noAddresses = 'No saved addresses';
  static const String noAddressesSubtitle =
      'Add an address, so we know where to bring your food.';
  static const String addressSaved = 'Address saved';
  static const String addressDeleted = 'Address deleted';
  static const String defaultChanged = 'Default address changed';
  static const String deleteAddressTitle = 'Delete this address?';
  static const String addressGone = 'This address was already deleted.';
  static const String editAddress = 'Edit Address';
  static const String saveAddress = 'Save Address';
  static const String houseLabel = 'Flat or house number, building';
  static const String houseHint = 'e.g. Flat 12, Shanti Niwas';
  static const String houseRequired = 'Enter the flat or house number';
  static const String areaLabel = 'Street, area or colony';
  static const String areaHint = 'e.g. Main Market Road';
  static const String areaRequired = 'Enter the street or area';
  static const String landmarkLabel = 'Landmark (optional)';
  static const String landmarkHint = 'e.g. Near SBI Bank';
  static const String cityLabel = 'City or town';
  static const String cityHint = 'e.g. Robertsganj';
  static const String cityRequired = 'Enter the city or town';
  static const String pincodeLabel = 'Pincode';
  static const String pincodeHint = 'e.g. 231216';
  static const String invalidPincode = 'Enter a 6-digit pincode';
  static const String contactTitle = 'Who should the rider call?';
  static const String contactNameLabel = 'Name';
  static const String contactNameRequired = 'Enter a name';
  static const String contactPhoneLabel = 'Phone number';
  static const String useAsDefault = 'Use as my default address';

  // ─── States ─────────────────────────────────────────────────────
  static const String loading = 'Loading...';
  static const String retry = 'Retry';
  static const String somethingWentWrong = 'Something went wrong';
  static const String connectionProblem = 'Connection problem';
  static const String serverUnavailableTitle = 'Server not available';

  /// For a 502, 503 or 504: the server is down or still waking up. The code
  /// stays in the text, so that a real problem can be reported.
  static String serverUnavailable(int status) =>
      'The server is not answering right now. It may be starting up, so try '
      'again in a minute. (Error $status)';
  static String serverError(int status) =>
      'Something went wrong on the server. (Error $status)';
  static const String noInternet = 'No internet connection';
  static const String noInternetSubtitle =
      'Please check your connection and try again';
  static const String timeout = 'Request timed out';
  static const String timeoutSubtitle = 'Please try again later';
  static const String loginExpired =
      'Your login has expired. Please log in again.';
  static const String unexpectedResponse =
      'The server sent an unexpected answer. Please try again.';
  static const String noResults = 'No results found';
  static const String noResultsSubtitle = 'Try a different search';
}

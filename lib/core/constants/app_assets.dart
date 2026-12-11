/// Centralized asset path references.
/// Always reference images, icons, and animations through this class.
class AppAssets {
  AppAssets._();

  // ─── Image paths ────────────────────────────────────────────────
  static const String _imagesBase = 'assets/images';
  static const String _iconsBase = 'assets/icons';
  static const String _lottieBase = 'assets/lottie';

  // ─── Logo / Branding ───────────────────────────────────────────
  static const String logo = '$_imagesBase/logo.png';
  static const String logoWhite = '$_imagesBase/logo_white.png';
  static const String splash = '$_imagesBase/splash_bg.png';

  // ─── Onboarding / Illustrations ────────────────────────────────
  static const String onboarding1 = '$_imagesBase/onboarding_1.png';
  static const String onboarding2 = '$_imagesBase/onboarding_2.png';
  static const String onboarding3 = '$_imagesBase/onboarding_3.png';

  // ─── Placeholders ──────────────────────────────────────────────
  static const String foodPlaceholder = '$_imagesBase/food_placeholder.png';
  static const String restaurantPlaceholder = '$_imagesBase/restaurant_placeholder.png';
  static const String avatarPlaceholder = '$_imagesBase/avatar_placeholder.png';

  // ─── State Illustrations ───────────────────────────────────────
  static const String emptyCart = '$_imagesBase/empty_cart.png';
  static const String emptySearch = '$_imagesBase/empty_search.png';
  static const String noInternet = '$_imagesBase/no_internet.png';
  static const String errorGeneric = '$_imagesBase/error_generic.png';
  static const String orderSuccess = '$_imagesBase/order_success.png';

  // ─── Category Icons ────────────────────────────────────────────
  static const String icBiryani = '$_iconsBase/ic_biryani.svg';
  static const String icPizza = '$_iconsBase/ic_pizza.svg';
  static const String icBurger = '$_iconsBase/ic_burger.svg';
  static const String icDessert = '$_iconsBase/ic_dessert.svg';
  static const String icChinese = '$_iconsBase/ic_chinese.svg';
  static const String icSouthIndian = '$_iconsBase/ic_south_indian.svg';
  static const String icNorthIndian = '$_iconsBase/ic_north_indian.svg';
  static const String icDrinks = '$_iconsBase/ic_drinks.svg';

  // ─── Misc Icons ────────────────────────────────────────────────
  static const String icLocation = '$_iconsBase/ic_location.svg';
  static const String icSearch = '$_iconsBase/ic_search.svg';
  static const String icCart = '$_iconsBase/ic_cart.svg';
  static const String icProfile = '$_iconsBase/ic_profile.svg';
  static const String icStar = '$_iconsBase/ic_star.svg';
  static const String icClock = '$_iconsBase/ic_clock.svg';
  static const String icVeg = '$_iconsBase/ic_veg.svg';
  static const String icNonVeg = '$_iconsBase/ic_non_veg.svg';
  static const String icOffer = '$_iconsBase/ic_offer.svg';

  // ─── Lottie Animations ─────────────────────────────────────────
  static const String lottieLoading = '$_lottieBase/loading.json';
  static const String lottieSuccess = '$_lottieBase/success.json';
  static const String lottieError = '$_lottieBase/error.json';
  static const String lottieEmpty = '$_lottieBase/empty.json';
  static const String lottieDelivery = '$_lottieBase/delivery.json';
}

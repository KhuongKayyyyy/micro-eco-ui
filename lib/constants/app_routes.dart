class AppRoutes {
  static const String splash = '/splash';

  //auth routes
  static const String signIn = '/signIn';
  static const String signUp = '/signUp';
  static const String forgetPassword = '/forgetPassword';
  static const String otp = '/otp';
  static const String resetPassword = '/resetPassword';

  //tab routes
  static const String tabScreen = '/tabScreen';
  static const String home = '/home';

  /// Full-screen search overlay (root navigator). The Search tab itself has no
  /// named route, so this name is reused for the overlay.
  static const String search = '/search';
  static const String searchResults = '/searchResults';
  static const String favorite = '/favorite';
  static const String cart = '/cart';
  static const String account = '/account';

  //notification routes
  static const String notification = '/notification';

  //account routes
  static const String myOrders = '/myOrders';
  static const String orderDetail = '/orderDetail';
  static const String myDetail = '/myDetail';
  static const String changePassword = '/changePassword';
  static const String addressBook = '/addressBook';
  static const String addAddress = '/addAddress';
  static const String provinceSelect = '/provinceSelect';
  static const String myReviews = '/myReviews';
  static const String paymentMethods = '/paymentMethods';
  static const String addNewCard = '/addNewCard';
  static const String notiSetting = '/notiSetting';
  static const String helpCenter = '/helpCenter';
  static const String customerService = '/customerService';
  static const String faqs = '/faqs';
  static const String language = '/language';
  static const String logout = '/logout';

  //product routes
  static const String productList = '/productList';
  static const String productDetail = '/productDetail';
  static const String reviews = '/reviews';
  static const String writeReview = '/writeReview';
  static const String compare = '/compare';

  //checkout routes (root navigator)
  static const String checkout = '/checkout';
  static const String orderSuccess = '/orderSuccess';
}

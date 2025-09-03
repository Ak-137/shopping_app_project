class AppConstants {
  // App Info
  static const String appName = 'Shopping App';
  static const String appVersion = '1.0.0';

  // Database
  static const String databaseName = 'shopping_app.db';
  static const int databaseVersion = 1;

  // Table Names
  static const String usersTable = 'users';
  static const String productsTable = 'products';
  static const String cartItemsTable = 'cart_items';
  static const String wishlistTable = 'wishlist';
  static const String ordersTable = 'orders';

  // SharedPreferences Keys
  static const String isLoggedInKey = 'is_logged_in';
  static const String userIdKey = 'user_id';
  static const String userEmailKey = 'user_email';

  // Default Values
  static const String defaultProfileImage = 'assets/images/default_profile.png';
  static const String defaultProductImage = 'assets/images/default_product.png';

  // API Endpoints (for future use)
  static const String baseUrl = 'https://api.shoppingapp.com';
  static const String productsEndpoint = '/products';
  static const String authEndpoint = '/auth';

  // Product Categories
  static const List<String> productCategories = [
    'Electronics',
    'Clothing',
    'Books',
    'Home & Garden',
    'Sports',
    'Beauty & Health',
    'Toys',
    'Food & Beverages',
  ];

  // Validation
  static const int minPasswordLength = 6;
  static const int maxUsernameLength = 20;
  static const int minUsernameLength = 3;
}

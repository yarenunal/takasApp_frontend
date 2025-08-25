class AppConstants {
  // API URLs
  static const String baseUrl = 'http://localhost:8000/api/v1';
  static const String authEndpoint = '/auth';
  static const String categoriesEndpoint = '/categories';
  static const String productsEndpoint = '/products';
  static const String usersEndpoint = '/users';

  // App Info
  static const String appName = 'Takas Uygulaması';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'İkinci el ürünlerinizi satın veya takas edin';

  // Colors
  static const int primaryColor = 0xFF2196F3; // Blue
  static const int secondaryColor = 0xFF4CAF50; // Green
  static const int accentColor = 0xFFFF9800; // Orange
  static const int errorColor = 0xFFF44336; // Red
  static const int successColor = 0xFF4CAF50; // Green
  static const int warningColor = 0xFFFF9800; // Orange

  // Dimensions
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double borderRadius = 8.0;
  static const double largeBorderRadius = 12.0;

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // Storage Keys
  static const String userTokenKey = 'user_token';
  static const String userDataKey = 'user_data';
  static const String isFirstLaunchKey = 'is_first_launch';

  // Validation
  static const int minPhoneLength = 10;
  static const int maxPhoneLength = 15;
  static const int minOtpLength = 4;
  static const int maxOtpLength = 6;
  static const int minNameLength = 2;
  static const int maxNameLength = 50;

  // Error Messages
  static const String networkError = 'Ağ bağlantısı hatası';
  static const String serverError = 'Sunucu hatası';
  static const String unknownError = 'Bilinmeyen hata';
  static const String invalidPhone = 'Geçersiz telefon numarası';
  static const String invalidOtp = 'Geçersiz OTP kodu';
  static const String invalidName = 'Geçersiz isim';
  static const String invalidLocation = 'Geçersiz konum';

  // Success Messages
  static const String otpSent = 'OTP kodunuz gönderildi';
  static const String loginSuccess = 'Giriş başarılı';
  static const String profileUpdated = 'Profil güncellendi';
  static const String productAdded = 'Ürün eklendi';
  static const String productUpdated = 'Ürün güncellendi';
  static const String productDeleted = 'Ürün silindi';
}

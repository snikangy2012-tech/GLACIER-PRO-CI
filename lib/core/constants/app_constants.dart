/// App-wide constants
class AppConstants {
  // App Info
  static const String appName = 'Glacier Pro CI';
  static const String appVersion = '1.0.0';

  // API Configuration
  static const String apiBaseUrl = 'http://192.168.1.15:3000/api';
  static const Duration apiTimeout = Duration(seconds: 30);

  // Storage Keys
  static const String authTokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userDataKey = 'user_data';

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Business Constants
  static const int maxCupsPerDay = 600;
  static const double defaultBufferPercentage = 0.10; // 10%
  static const double tvaRate = 0.18; // 18% TVA Côte d'Ivoire

  // Time Constants
  static const String productionCronTime = '20:00'; // 8 PM
  static const String deliveryStartTime = '05:00'; // 5 AM
  static const String deliveryEndTime = '08:00'; // 8 AM
}

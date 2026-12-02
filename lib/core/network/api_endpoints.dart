/// Centralized API Endpoints Configuration
class ApiEndpoints {
  // Base URLs
  static const String liveBaseUrl =
      'https://vaishavi-beauty-services-backend.vercel.app';
  static const String localBaseUrl = 'http://localhost:5001';
  static const String localAndroidEmulatorUrl = 'http://10.0.2.2:5001';
  static const String localLanUrl = 'http://192.168.1.67:5001';

  /// Active base URL
  /// - Use [liveBaseUrl] for production / phone on any Wi-Fi or mobile data
  /// - Use [localBaseUrl] if your phone is plugged in with `adb reverse tcp:5001 tcp:5001`
  /// - Use [localLanUrl] if your phone is on the same local Wi-Fi network as this Mac
  /// - Use [localAndroidEmulatorUrl] if testing on an Android Emulator
  static const String baseUrl = liveBaseUrl;

  // Health
  static const String health = '/api/health';

  // Banners
  static const String banners = '/api/banners';
  static const String adminBanners = '/api/admin/banners';

  // Catalog
  static const String categories = '/api/categories';
  static const String services = '/api/services';

  // Bookings & Slots
  static const String bookings = '/api/bookings';
  static const String userBookings = '/api/user/bookings';
  static const String slots = '/api/slots';
  static const String slotsAvailability = '/api/slots/availability';

  // Auth & Profile
  static const String authLogin = '/api/auth/login';
  static const String authUserLogin = '/api/auth/user-login';
  static const String authRegister = '/api/user/auth/register';
  static const String authForgotPassword = '/api/user/auth/forgot-password';
  static const String authVerifyResetOtp = '/api/user/auth/verify-reset-otp';
  static const String authResetPassword = '/api/user/auth/reset-password';
  static const String authMe = '/api/auth/me';
  static const String userProfile = '/api/user/profile';
  static const String userProfilePassword = '/api/user/profile/password';

  // Home Api
  static const String homeFetchApi = '/api/user/home';
}

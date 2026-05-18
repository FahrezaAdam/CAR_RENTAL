class ApiConfig {
  static const String baseUrl = 'https://car-rental-api-silk.vercel.app/api';

  // Auth
  static const String login    = '/auth/login';
  static const String register = '/auth/register';
  static const String profile  = '/auth/profile';

  // Cars
  static const String cars = '/cars';
  static const String adminCars = '/cars';

  // Bookings
  static const String bookings   = '/bookings';
  static const String myBookings = '/bookings/my-bookings';

  // Payments
  static const String payments   = '/payments';
  static const String myPayments = '/payments/my-payments';

  // SharedPrefs keys
  static const String tokenKey = 'auth_token';
  static const String userKey  = 'user_data';
  static const String roleKey  = 'user_role';
}
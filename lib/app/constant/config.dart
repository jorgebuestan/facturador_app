class ApiConstants {
  static const String baseUrl = 'http://3.81.87.228/facturador/api/movil';

  // Auth endpoints
  static const String loginEndpoint = '/login';
  static const String userProfileEndpoint = '/usuario';
  static const String logoutEndpoint = '/auth/logout';
  static const String refreshTokenEndpoint = '/auth/refresh';

  // Headers
  static const String contentTypeHeader = 'Content-Type';
  static const String authorizationHeader = 'Authorization';
  static const String applicationJson = 'application/json';
  static const String acceptHeader = 'Accept';

  // Storage keys
  static const String authTokenKey = 'access_token';
  static const String userDataKey = 'user_data';
  static const String refreshTokenKey = 'refresh_token';

  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 5);
  static const Duration receiveTimeout = Duration(seconds: 30);
}

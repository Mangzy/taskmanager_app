class ApiConfig {
  // For Android emulator, use 10.0.2.2 instead of 127.0.0.1 or localhost
  static const String baseUrl = 'http://10.0.2.2:8080/api';

  // For testing with a real device on same network, you might use:
  // static const String baseUrl = 'http://192.168.1.100:8000/api';
  // or for production:
  // static const String baseUrl = 'https://yourdomain.com/api';

  // API endpoints
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String logoutEndpoint = '/auth/logout';
  static const String tasksEndpoint = '/tasks';
  static const String categoriesEndpoint = '/categories';

  // Request timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration requestTimeout = Duration(seconds: 30);
}

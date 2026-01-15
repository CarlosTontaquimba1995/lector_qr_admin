class ApiConstants {
  // URL base de la API
  static const String baseUrl = 'http://localhost:3000/api';

  // Endpoints
  static const String validateTicket = '/tickets/validar';
  static const String login = '/auth/login';

  // Headers
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
  };

  // Tiempo de espera para las peticiones
  static const Duration timeout = Duration(seconds: 30);
}

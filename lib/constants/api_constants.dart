import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConstants {
  // URL base de la API
  static String get baseUrl => dotenv.get('API_BASE_URL');

  // Endpoints
  static const String validateTicket = '/tickets/validar';
  static const String login = '/auth/login';

  // Headers
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
  };

  // Tiempo de espera para las peticiones
  static const Duration timeout = Duration(seconds: 30);

  // Inicializar las variables de entorno
  static Future<void> init() async {
    await dotenv.load(fileName: '.env');
  }
}

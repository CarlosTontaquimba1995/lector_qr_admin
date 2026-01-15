import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConstants {
  // URL base de la API
  static String get baseUrl {
    final url = dotenv.get('API_BASE_URL', fallback: '');
    assert(url.isNotEmpty, 'API_BASE_URL no está configurado en .env');
    return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }
  // Endpoints
  static const String validateTicket = '/tickets/validar';
  static const String login = '/auth/login';
  // Headers
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  // Tiempo de espera para las peticiones
  static const Duration timeout = Duration(seconds: 30);
  // Inicializar las variables de entorno
  static Future<void> init() async {
    try {
      await dotenv.load(fileName: '.env');
      if (baseUrl.isEmpty) {
        throw Exception('API_BASE_URL no está configurado en .env');
      }
    } catch (e) {
      throw Exception('Error al cargar las variables de entorno: $e');
    }
  }
}

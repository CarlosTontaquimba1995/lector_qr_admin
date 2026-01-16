import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_interceptor/http/intercepted_client.dart';
import '../interceptors/auth_interceptor.dart';
import '../constants/api_constants.dart';
import '../models/ticket_validation_response.dart';

class TicketService {
  // Create an HTTP client with interceptor
  static final http.Client client = InterceptedClient.build(
    interceptors: [AuthInterceptor()],
    requestTimeout: const Duration(seconds: 30),
  );

  static Future<TicketValidationResponse> validateQRCode(String qrCode) async {
    print('\n🚀 Starting QR code validation');
    try {
      final requestUrl =
          '${ApiConstants.baseUrl}${ApiConstants.validateTicket}';
      final requestBody = {
        'token_escaneado': qrCode,
        'id_puerta': 'puerta-principal-1',
      };

      print('🔗 Request URL: $requestUrl');
      print('📦 Request body: $requestBody');

      final response = await client
          .post(
        Uri.parse(requestUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      )
          .timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          print('⏱️ Request timed out');
          throw Exception('Request timed out');
        },
      );

      print('✅ Status Code: ${response.statusCode}');
      print('📥 Response: ${response.body}');

      final responseData = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200) {
        return TicketValidationResponse.fromJson(responseData);
      } else {
        return TicketValidationResponse(
          success: false,
          error: responseData['error'] ?? 'Error al validar el ticket',
          codigo: responseData['codigo'],
          fechaUso: responseData['fecha_uso'],
        );
      }
    } on FormatException catch (e) {
      print('❌ Error parsing response: $e');
      return TicketValidationResponse(
        success: false,
        error: 'Error en el formato de la respuesta del servidor',
        codigo: 'FORMAT_ERROR',
      );
    } on http.ClientException catch (e) {
      print('🌐 Network error: $e');
      return TicketValidationResponse(
        success: false,
        error: 'Error de conexión de red',
        codigo: 'NETWORK_ERROR',
      );
    } catch (e) {
      print('🔥 Unexpected error: $e');
      return TicketValidationResponse(
        success: false,
        error: 'Error inesperado: ${e.toString()}',
        codigo: 'UNKNOWN_ERROR',
      );
    }
  }
}

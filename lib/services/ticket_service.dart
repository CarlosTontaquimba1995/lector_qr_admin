import 'dart:convert';
import '../constants/api_constants.dart';
import '../models/ticket_validation_response.dart';
import 'http_service.dart';

class TicketService {
  // Valida un código QR escaneado
  static Future<TicketValidationResponse> validateQRCode(String qrCode) async {
    try {
      final response = await HttpService.post(
        '${ApiConstants.baseUrl}${ApiConstants.validateTicket}',
        body: {
          'token_escaneado': qrCode,
          'id_puerta': 'puerta-principal-1',
        },
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return TicketValidationResponse.fromJson({
          'success': true,
          'message': responseData['message'] ?? 'Validación exitosa',
          'data': responseData,
        });
      } else {
        return TicketValidationResponse.fromJson({
          'success': false,
          'message': responseData['message'] ?? 'Error al validar el ticket',
          'error': responseData['error'],
          'codigo': responseData['codigo'],
          'fecha_uso': responseData['fecha_uso'],
        });
      }
    } catch (e) {
      return TicketValidationResponse(
        success: false,
        message: 'Error de conexión',
        error: e.toString(),
      );
    }
  }
}

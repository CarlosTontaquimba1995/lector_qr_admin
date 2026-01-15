class TicketValidationResponse {
  final bool success;
  final String message;
  final Map<String, dynamic>? data;
  final String? error;
  final String? codigo;
  final String? fechaUso;

  TicketValidationResponse({
    required this.success,
    required this.message,
    this.data,
    this.error,
    this.codigo,
    this.fechaUso,
  });

  factory TicketValidationResponse.fromJson(Map<String, dynamic> json) {
    return TicketValidationResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'],
      error: json['error'],
      codigo: json['codigo'],
      fechaUso: json['fecha_uso'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data,
      'error': error,
    };
  }
}

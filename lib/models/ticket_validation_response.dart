class TicketValidationResponse {
  final bool success;
  final String message;
  final Map<String, dynamic>? data;
  final String? error;

  TicketValidationResponse({
    required this.success,
    required this.message,
    this.data,
    this.error,
  });

  factory TicketValidationResponse.fromJson(Map<String, dynamic> json) {
    return TicketValidationResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'],
      error: json['error'],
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

class TicketDetail {
  final String type;
  final int price;
  final int total;
  final int quantity;

  TicketDetail({
    required this.type,
    required this.price,
    required this.total,
    required this.quantity,
  });

  factory TicketDetail.fromJson(Map<String, dynamic> json) {
    return TicketDetail(
      type: json['type'] ?? '',
      price: json['price'] ?? 0,
      total: json['total'] ?? 0,
      quantity: json['quantity'] ?? 0,
    );
  }
}

class TicketValidationResponse {
  final bool success;
  final String? nombreCliente;
  final String? mensaje;
  final String? fechaUso;
  final List<TicketDetail> detalles;
  final String? nombreEvento;
  final String? montoTotal;
  final String? uuidTicket;
  final String? error;
  final String? codigo;

  TicketValidationResponse({
    required this.success,
    this.nombreCliente,
    this.mensaje,
    this.fechaUso,
    List<TicketDetail>? detalles,
    this.nombreEvento,
    this.montoTotal,
    this.uuidTicket,
    this.error,
    this.codigo,
  }) : detalles = detalles ?? [];

  factory TicketValidationResponse.fromJson(Map<String, dynamic> json) {
    if (json['success'] == true) {
      return TicketValidationResponse(
        success: true,
        nombreCliente: json['nombre_cliente'],
        mensaje: json['mensaje'],
        fechaUso: json['fecha_uso'],
        detalles: (json['detalles'] as List<dynamic>?)
                ?.map((e) => TicketDetail.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        nombreEvento: json['nombre_evento'],
        montoTotal: json['monto_total'],
        uuidTicket: json['uuid_ticket'],
      );
    } else {
      return TicketValidationResponse(
        success: false,
        error: json['error'],
        codigo: json['codigo'],
        fechaUso: json['fecha_uso'],
      );
    }
  }

  Map<String, dynamic> toJson() {
    if (success) {
      return {
        'success': true,
        'nombre_cliente': nombreCliente,
        'mensaje': mensaje,
        'fecha_uso': fechaUso,
        'detalles': detalles
            .map((e) => {
                  'type': e.type,
                  'price': e.price,
                  'total': e.total,
                  'quantity': e.quantity,
                })
            .toList(),
        'nombre_evento': nombreEvento,
        'monto_total': montoTotal,
        'uuid_ticket': uuidTicket,
      };
    } else {
      return {
        'success': false,
        'error': error,
        'codigo': codigo,
        'fecha_uso': fechaUso,
      };
    }
  }
}

import 'package:flutter/material.dart';
import '../models/ticket_validation_response.dart';

class TicketDetailsDialog extends StatelessWidget {
  final TicketValidationResponse ticket;
  final VoidCallback onClose;

  const TicketDetailsDialog({
    Key? key,
    required this.ticket,
    required this.onClose,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Column(
        children: [
          const Icon(Icons.confirmation_number, size: 48, color: Colors.green),
          const SizedBox(height: 16),
          Text(
            '¡Entrada Válida!',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            ticket.nombreEvento ?? 'Evento',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildInfoRow(
                'Cliente:', ticket.nombreCliente ?? 'No especificado'),
            const SizedBox(height: 8),
            _buildInfoRow('Código:', ticket.uuidTicket ?? 'N/A'),
            const SizedBox(height: 8),
            _buildInfoRow('Fecha de uso:', _formatDate(ticket.fechaUso)),
            const SizedBox(height: 8),
            _buildInfoRow('Monto total:', 'S/ ${ticket.montoTotal ?? '0.00'}'),
            const SizedBox(height: 16),
            const Text('Detalles de la compra:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            ..._buildTicketDetails(ticket.detalles),
          ],
        ),
      ),
      actions: [
        Center(
          child: ElevatedButton(
            onPressed: onClose,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Aceptar',
                style: TextStyle(fontSize: 16, color: Colors.white)),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 14),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  List<Widget> _buildTicketDetails(List<TicketDetail> detalles) {
    if (detalles.isEmpty) {
      return [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8.0),
          child: Text('No hay detalles disponibles',
              style: TextStyle(fontStyle: FontStyle.italic)),
        ),
      ];
    }

    return [
      const SizedBox(height: 8),
      ...detalles
          .map((detalle) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        detalle.type.toUpperCase(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildDetailRow('Cantidad:', '${detalle.quantity}'),
                      _buildDetailRow('Precio unitario:',
                          'S/ ${detalle.price.toStringAsFixed(2)}'),
                      _buildDetailRow('Subtotal:',
                          'S/ ${detalle.total.toStringAsFixed(2)}'),
                    ],
                  ),
                ),
              ))
          .toList(),
    ];
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: Colors.grey),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'No especificada';
    try {
      final dateTime = DateTime.parse(dateString).toLocal();
      return '${_twoDigits(dateTime.day)}/${_twoDigits(dateTime.month)}/${dateTime.year} ${_twoDigits(dateTime.hour)}:${_twoDigits(dateTime.minute)}';
    } catch (e) {
      return dateString;
    }
  }

  String _twoDigits(int n) => n.toString().padLeft(2, '0');
}

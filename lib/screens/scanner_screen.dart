import 'package:flutter/material.dart';
import 'package:lector_qr_admin/models/ticket_validation_response.dart';
import 'package:lector_qr_admin/screens/login_screen.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/ticket_service.dart';
import '../widgets/custom_alert_dialog.dart';
import '../widgets/ticket_details_dialog.dart';
import '../services/auth_service.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({Key? key}) : super(key: key);

  @override
  ScannerScreenState createState() => ScannerScreenState();
}

class ScannerScreenState extends State<ScannerScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
    torchEnabled: false,
  );

  bool _isLoading = false;
  bool _isProcessing = false;
  String? _lastScannedCode;
  DateTime? _lastScanTime;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _validateQRCode(String qrCode) async {
    // Evitar múltiples escaneos del mismo código o escaneos muy seguidos
    final now = DateTime.now();
    if (_isProcessing ||
        qrCode == _lastScannedCode ||
        (_lastScanTime != null &&
            now.difference(_lastScanTime!).inSeconds < 2)) {
      return;
    }

    _lastScannedCode = qrCode;
    _lastScanTime = now;
    _isProcessing = true;

    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await TicketService.validateQRCode(qrCode);

      if (!mounted) return;

      if (result.codigo == 'TICKET_YA_USADO') {
        final fechaUso = result.fechaUso != null
            ? '\n\nFecha de uso: ${DateTime.parse(result.fechaUso!).toLocal().toString().substring(0, 16)}'
            : '';
        await _showResultDialog(
          'Ticket ya utilizado',
          '${result.error}$fechaUso',
          Icons.warning_amber_rounded,
          Colors.orange,
        );
      } else if (result.codigo == 'TICKET_NO_ENCONTRADO') {
        await _showResultDialog(
          'Ticket no encontrado',
          'El código escaneado no existe en el sistema.\n\nPor favor, verifica el código e inténtalo de nuevo.',
          Icons.error_outline,
          Colors.orange,
        );
      } else if (result.success) {
        await _showTicketDetails(result);
      } else {
        await _showResultDialog(
          'Error',
          result.error ?? result.mensaje ?? 'Error desconocido',
          Icons.error,
          Colors.red,
        );
      }
    } catch (e) {
      if (!mounted) return;
      await _showResultDialog(
        'Error',
        'Error al validar el código QR: $e',
        Icons.error,
        Colors.red,
      );
    } finally {
      _isProcessing = false;
      
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _showResultDialog(
      String title, String message, IconData icon, Color color) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CustomAlertDialog(
        title: title,
        message: message,
        icon: icon,
        iconColor: color,
        onPressed: () => Navigator.of(context).pop(),
      ),
    );
  }

  Future<void> _showTicketDetails(TicketValidationResponse ticket) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => TicketDetailsDialog(
        ticket: ticket,
        onClose: () => Navigator.of(context).pop(),
      ),
    );
  }

  Future<void> _handleLogout() async {
    try {
      await AuthService.logout();
      if (!mounted) return;
      if (!context.mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al cerrar sesión')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escanear Código QR'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: ValueListenableBuilder(
              valueListenable: _controller.torchState,
              builder: (context, state, _) {
                return Icon(
                  state == TorchState.off ? Icons.flash_off : Icons.flash_on,
                  color: Colors.white,
                );
              },
            ),
            onPressed: () => _controller.toggleTorch(),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
          ),
        ],
      ),
      body: Stack(
        children: [
          // Vista del escáner
          MobileScanner(
            controller: _controller,
            onDetect: (capture) {
              if (_isLoading || _isProcessing) return;

              final barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                final code = barcode.rawValue;
                if (code != null) {
                  _validateQRCode(code);
                  break; // Procesar solo un código a la vez
                }
              }
            },
          ),

          // Overlay de carga
          if (_isLoading)
            Container(
              color: Colors.black54,
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 16),
                    Text(
                      'Validando código...',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Positioned(
                        bottom: 32,
                        left: 16,
                        right: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(8),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
              child: const Text(
                'Escanea el código QR del ticket para validar la entrada',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

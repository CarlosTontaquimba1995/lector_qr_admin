import 'package:flutter/material.dart';
import 'package:lector_qr_admin/screens/login_screen.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../services/ticket_service.dart';
import '../widgets/custom_alert_dialog.dart';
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
  bool _isScanning = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _validateQRCode(String qrCode) async {
    if (!mounted) return;

    setState(() {
      _isScanning = false;
      _isLoading = true;
    });

    try {
      final result = await TicketService.validateQRCode(qrCode);

      if (!mounted) return;

      if (result.success) {
        await _showResultDialog(
            '¡Válido!', result.message, Icons.check_circle, Colors.green);
      } else {
        await _showResultDialog(
            'Error', result.message, Icons.error, Colors.red);
      }
    } catch (e) {
      if (!mounted) return;
      await _showResultDialog('Error', 'Error al validar el código QR: $e',
          Icons.error, Colors.red);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isScanning = true;
          // Reiniciar el escáner
          _controller.start();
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
              builder: (context, state, child) {
                return Icon(
                    state == TorchState.off ? Icons.flash_off : Icons.flash_on);
              },
            ),
            onPressed: () async {
              await _controller.toggleTorch();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              // Cerrar sesión
              await AuthService.logout();
              if (!mounted) return;
              if (!context.mounted) return;

              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          if (_isScanning)
            MobileScanner(
              controller: _controller,
              onDetect: (capture) {
                final List<Barcode> barcodes = capture.barcodes;
                for (final barcode in barcodes) {
                  final String? code = barcode.rawValue;
                  if (code != null && _isScanning) {
                    _validateQRCode(code);
                  }
                }
              },
            ),
          if (_isLoading)
            const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SpinKitFadingCircle(color: Colors.blue, size: 50.0),
                  SizedBox(height: 16),
                  Text(
                    'Validando código...',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          if (!_isLoading && !_isScanning)
            Center(
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isScanning = true;
                  });
                },
                child: const Text('Escanear otro código'),
              ),
            ),
          Positioned(
            bottom: 32,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: const Text(
                'Escanea el código QR del ticket para validar la entrada',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      offset: Offset(1.0, 1.0),
                      blurRadius: 3.0,
                      color: Colors.black87,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

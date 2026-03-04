import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class SupervisionQrScannerScreen extends StatefulWidget {
  static const routeName = "SupervisionQrScannerScreen";

  const SupervisionQrScannerScreen({super.key});

  @override
  State<SupervisionQrScannerScreen> createState() =>
      _SupervisionQrScannerScreenState();
}

class _SupervisionQrScannerScreenState extends State<SupervisionQrScannerScreen> {
  final MobileScannerController _controller = MobileScannerController();
  bool _done = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish(String value) {
    if (_done) return;
    _done = true;
    Navigator.pop(context, value); // ✅ return the scanned value
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Scan QR"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on),
            onPressed: () => _controller.toggleTorch(),
          ),
          IconButton(
            icon: const Icon(Icons.cameraswitch),
            onPressed: () => _controller.switchCamera(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: (capture) {
              final barcode = capture.barcodes.firstOrNull;
              final raw = barcode?.rawValue;
              if (raw != null && raw.trim().isNotEmpty) {
                _finish(raw.trim());
              }
            },
          ),

          // simple scanning frame overlay
          Align(
            alignment: Alignment.center,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white70, width: 2),
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),

          const Positioned(
            left: 0,
            right: 0,
            bottom: 40,
            child: Text(
              "Align QR inside the frame",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }
}

extension _FirstOrNullExt<E> on List<E> {
  E? get firstOrNull => isEmpty ? null : first;
}
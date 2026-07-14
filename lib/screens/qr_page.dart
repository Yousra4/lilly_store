import 'dart:async';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lili_store/utils/colors.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QRPage extends StatefulWidget {
  const QRPage({super.key});

  @override
  State<QRPage> createState() => _QRPageState();
}

class _QRPageState extends State<QRPage> {
  late final MobileScannerController _controller;
  String? _lastScan;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController();
  }

  @override
  void reassemble() {
    super.reassemble();
    if (kDebugMode) {
      unawaited(_controller.stop());
      unawaited(_controller.start());
    }
  }

  void _onDetect(BarcodeCapture capture) {
    if (!mounted) return;
    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;
    final first = barcodes.first;
    final value = first.rawValue ?? first.displayValue;
    if (value == null || value.isEmpty) return;
    setState(() => _lastScan = value);
    log('QR scan: $value');
  }

  @override
  void dispose() {
    unawaited(_controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: CustomColors.MainColor,
        title: const Text('Scan'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Toggle flash',
            onPressed: () => _controller.toggleTorch(),
            icon: const Icon(Icons.flash_on_outlined),
          ),
          IconButton(
            tooltip: 'Switch camera',
            onPressed: () => _controller.switchCamera(),
            icon: const Icon(Icons.cameraswitch_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_lastScan != null)
            Material(
              color: CustomColors.MainColor.withValues(alpha: 0.12),
              child: ListTile(
                title: const Text('Last scan'),
                subtitle: Text(
                  _lastScan!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          Expanded(child: _buildScanner(context)),
        ],
      ),
    );
  }

  Widget _buildScanner(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final double cutOut = (size.width < 400 || size.height < 400)
            ? 150.0
            : 300.0;
        final scanWindow = Rect.fromCenter(
          center: size.center(Offset.zero),
          width: cutOut,
          height: cutOut,
        );

        return Stack(
          fit: StackFit.expand,
          children: [
            MobileScanner(
              controller: _controller,
              fit: BoxFit.cover,
              scanWindow: kIsWeb ? null : scanWindow,
              onDetect: _onDetect,
              errorBuilder: (context, error) {
                final denied = error.errorCode ==
                    MobileScannerErrorCode.permissionDenied;
                return ColoredBox(
                  color: Colors.black87,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        denied
                            ? 'Camera permission is required to scan QR codes.'
                            : error.errorCode.message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                );
              },
            ),
            if (!kIsWeb)
              IgnorePointer(
                child: ScanWindowOverlay(
                  controller: _controller,
                  scanWindow: scanWindow,
                  borderColor: Colors.red,
                  borderRadius: BorderRadius.circular(10),
                  borderWidth: 10,
                ),
              ),
          ],
        );
      },
    );
  }
}

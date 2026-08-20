import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/network/band_connect_service.dart';
import '../../../core/providers/providers.dart';

class ScanJoinSheet extends ConsumerStatefulWidget {
  const ScanJoinSheet({super.key});

  @override
  ConsumerState<ScanJoinSheet> createState() => _ScanJoinSheetState();
}

class _ScanJoinSheetState extends ConsumerState<ScanJoinSheet> {
  bool _connecting = false;
  String? _error;

  void _onDetect(BarcodeCapture capture) {
    if (_connecting) return;

    final barcode = capture.barcodes.firstOrNull;
    final raw = barcode?.rawValue;
    if (raw == null) return;

    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final host = data['host'] as String?;
      final port = data['port'] as int?;

      if (host == null || port == null) {
        setState(() => _error = 'Invalid QR code');
        return;
      }

      _connect(host, port);
    } catch (_) {
      setState(() => _error = 'Could not decode QR code');
    }
  }

  Future<void> _connect(String host, int port) async {
    setState(() {
      _connecting = true;
      _error = null;
    });

    final service = ref.read(connectionServiceProvider);
    await service.connectToHost(host, port);

    if (!mounted) return;

    if (service.state == NetConnectionState.connected) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _connecting = false;
        _error = service.errorMessage ?? 'Connection failed';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.7,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.qr_code_scanner, color: AppColors.accent),
                const SizedBox(width: 8),
                const Text('Scan QR Code', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: MobileScanner(
                onDetect: _onDetect,
                fit: BoxFit.cover,
                errorBuilder: (context, error) {
                  return Container(
                    color: AppColors.background,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red, size: 48),
                          const SizedBox(height: 16),
                          Text('Camera error: $error',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          if (_connecting || _error != null)
            Container(
              padding: const EdgeInsets.all(16),
              color: _error != null ? Colors.red.withValues(alpha: 0.1) : AppColors.surface,
              child: Row(
                children: [
                  if (_connecting) const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                  if (_connecting) const SizedBox(width: 12),
                  Icon(_error != null ? Icons.error : Icons.info, color: _error != null ? Colors.red : AppColors.textTertiary, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _error ?? 'Connecting...',
                      style: TextStyle(color: _error != null ? Colors.red : AppColors.textTertiary),
                    ),
                  ),
                  if (_error != null)
                    TextButton(
                      onPressed: () => setState(() => _error = null),
                      child: const Text('Dismiss'),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

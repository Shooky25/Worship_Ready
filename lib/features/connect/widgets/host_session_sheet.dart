import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../core/providers/providers.dart';
import '../../../core/theme/app_colors.dart';

class HostSessionSheet extends ConsumerStatefulWidget {
  const HostSessionSheet({super.key});

  @override
  ConsumerState<HostSessionSheet> createState() => _HostSessionSheetState();
}

class _HostSessionSheetState extends ConsumerState<HostSessionSheet> {
  String? _ip;
  String? _qrData;
  bool _starting = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startSession();
  }

  Future<void> _startSession() async {
    final service = ref.read(connectionServiceProvider);
    _ip = await service.getLocalIpAddress();

    if (_ip == null) {
      setState(() {
        _error = 'Could not detect local IP. Check your network connection.';
        _starting = false;
      });
      return;
    }

    try {
      await service.startHostServer();
      final sessionData = jsonEncode({
        'host': _ip,
        'port': 8080,
        'session': service.sessionId,
      });
      setState(() {
        _qrData = sessionData;
        _starting = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to start session: $e';
        _starting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.sensors, color: Color(0xFFFF9F0A)),
              const SizedBox(width: 8),
              const Text('Your Session', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => _stopSession(context),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Ask band members to scan this QR code to join.',
            style: TextStyle(color: AppColors.textTertiary, fontSize: 13),
          ),
          const SizedBox(height: 24),
          if (_starting)
            const CircularProgressIndicator()
          else if (_error != null)
            _buildError()
          else ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: QrImageView(
                data: _qrData!,
                version: QrVersions.auto,
                size: 220,
                eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Colors.black),
                dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: Colors.black),
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('IP', _ip!),
            const SizedBox(height: 4),
            _buildInfoRow('Port', '8080'),
            const SizedBox(height: 4),
            Consumer(builder: (context, ref, _) {
              final count = ref.watch(connectedMembersCountProvider);
              return _buildInfoRow('Connected', '$count member${count == 1 ? '' : 's'}');
            }),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _stopSession(context),
                icon: const Icon(Icons.stop, color: Colors.red),
                label: const Text('Stop session', style: TextStyle(color: Colors.red)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 32),
          const SizedBox(height: 8),
          Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _error = null;
                _starting = true;
              });
              _startSession();
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textTertiary, fontSize: 14)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }

  void _stopSession(BuildContext context) {
    ref.read(connectionServiceProvider).disconnect();
    Navigator.pop(context);
  }
}

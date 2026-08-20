import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

enum PedalAction { nextSection, prevSection, togglePlayback, nextSong, prevSong }

class PedalService {
  final void Function(PedalAction) onAction;
  bool _listening = false;
  bool _scanning = false;
  StreamSubscription<List<ScanResult>>? _scanSubscription;
  BluetoothDevice? _connectedDevice;

  PedalService({required this.onAction});

  bool get isListening => _listening;

  Future<void> start() async {
    if (_listening) return;
    _listening = true;
    HardwareKeyboard.instance.addHandler(_handleKey);
    _startBleScan();
  }

  bool _handleKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    if (event.logicalKey == LogicalKeyboardKey.pageUp) {
      onAction(PedalAction.prevSection);
      return true;
    }
    if (event.logicalKey == LogicalKeyboardKey.pageDown) {
      onAction(PedalAction.nextSection);
      return true;
    }
    if (event.logicalKey == LogicalKeyboardKey.space) {
      onAction(PedalAction.togglePlayback);
      return true;
    }
    return false;
  }

  Future<void> _startBleScan() async {
    if (_scanning) return;
    try {
      await FlutterBluePlus.startScan(withServices: [
        Guid('0000ffe0-0000-1000-8000-00805f9b34fb'),
        Guid('0000a000-0000-1000-8000-00805f9b34fb'),
      ], timeout: const Duration(seconds: 30));
      _scanning = true;
      _scanSubscription = FlutterBluePlus.scanResults.listen((results) async {
        for (final result in results) {
          if (_isPedalDevice(result.device)) {
            await _connectPedal(result.device);
            break;
          }
        }
      });
    } catch (e) {
      debugPrint('BLE scan failed: $e');
    }
  }

  bool _isPedalDevice(BluetoothDevice device) {
    final name = device.platformName.toLowerCase();
    return name.contains('pageflip') ||
        name.contains('airturn') ||
        name.contains('pedal') ||
        name.contains('foot') ||
        name.contains('switch') ||
        name.contains('blue)');
  }

  Future<void> _connectPedal(BluetoothDevice device) async {
    try {
      await _scanSubscription?.cancel();
      _scanning = false;
      await FlutterBluePlus.stopScan();

      await device.connect(timeout: const Duration(seconds: 10));
      _connectedDevice = device;

      device.discoverServices().then((services) {
        for (final service in services) {
          for (final char in service.characteristics) {
            if (char.properties.notify) {
              char.setNotifyValue(true);
              char.onValueReceived.listen((data) {
                _handlePedalData(data);
              });
            }
          }
        }
      });
    } catch (e) {
      debugPrint('BLE connection failed: $e');
    }
  }

  void _handlePedalData(List<int> data) {
    if (data.isEmpty) return;
    final byte = data.first;
    switch (byte) {
      case 0x01:
        onAction(PedalAction.nextSection);
      case 0x02:
        onAction(PedalAction.prevSection);
      case 0x03:
        onAction(PedalAction.togglePlayback);
      case 0x04:
        onAction(PedalAction.nextSong);
      case 0x05:
        onAction(PedalAction.prevSong);
    }
  }

  void stop() {
    _listening = false;
    HardwareKeyboard.instance.removeHandler(_handleKey);
    _scanSubscription?.cancel();
    _scanning = false;
    FlutterBluePlus.stopScan();
    _connectedDevice?.disconnect();
    _connectedDevice = null;
  }

  void dispose() {
    stop();
  }
}

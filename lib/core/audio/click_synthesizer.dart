import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

class ClickSynthesizer {
  static const int sampleRate = 44100;
  static const double accentFrequency = 880.0;
  static const double clickFrequency = 660.0;
  static const double durationSeconds = 0.05;
  static const double attackSeconds = 0.002;
  static const double releaseSeconds = 0.005;

  static Uint8List generateWav(double frequency) {
    final numSamples = (sampleRate * durationSeconds).round();
    final dataSize = numSamples * 2;
    final buffer = ByteData(44 + dataSize);

    buffer.setUint8(0, 0x52); buffer.setUint8(1, 0x49);
    buffer.setUint8(2, 0x46); buffer.setUint8(3, 0x46);
    buffer.setUint32(4, 36 + dataSize, Endian.little);
    buffer.setUint8(8, 0x57); buffer.setUint8(9, 0x41);
    buffer.setUint8(10, 0x56); buffer.setUint8(11, 0x45);

    buffer.setUint8(12, 0x66); buffer.setUint8(13, 0x6D);
    buffer.setUint8(14, 0x74); buffer.setUint8(15, 0x20);
    buffer.setUint32(16, 16, Endian.little);
    buffer.setUint16(20, 1, Endian.little);
    buffer.setUint16(22, 1, Endian.little);
    buffer.setUint32(24, sampleRate, Endian.little);
    buffer.setUint32(28, sampleRate * 2, Endian.little);
    buffer.setUint16(32, 2, Endian.little);
    buffer.setUint16(34, 16, Endian.little);

    buffer.setUint8(36, 0x64); buffer.setUint8(37, 0x61);
    buffer.setUint8(38, 0x74); buffer.setUint8(39, 0x61);
    buffer.setUint32(40, dataSize, Endian.little);

    final attackSamples = (sampleRate * attackSeconds).round();
    final releaseStart = numSamples - (sampleRate * releaseSeconds).round();

    for (int i = 0; i < numSamples; i++) {
      double envelope = 1.0;
      if (i < attackSamples) {
        envelope = i / attackSamples;
      } else if (i >= releaseStart) {
        envelope = 1.0 - (i - releaseStart) / (numSamples - releaseStart);
      }
      final t = i / sampleRate;
      final sample = envelope * 0.7 * sin(2 * pi * frequency * t);
      final pcm = (sample * 32767).round().clamp(-32768, 32767);
      buffer.setInt16(44 + i * 2, pcm, Endian.little);
    }

    return buffer.buffer.asUint8List();
  }

  static Future<String> _writeTemp(Uint8List bytes, String name) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/worship_ready_$name');
    await file.writeAsBytes(bytes);
    return file.path;
  }

  static Future<AudioSource> createAccentSource() async {
    final bytes = generateWav(accentFrequency);
    final path = await _writeTemp(bytes, 'accent.wav');
    return AudioSource.uri(Uri.file(path));
  }

  static Future<AudioSource> createClickSource() async {
    final bytes = generateWav(clickFrequency);
    final path = await _writeTemp(bytes, 'click.wav');
    return AudioSource.uri(Uri.file(path));
  }
}

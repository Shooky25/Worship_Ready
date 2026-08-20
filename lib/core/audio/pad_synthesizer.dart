import 'dart:math';
import 'dart:typed_data';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class PadSynthesizer {
  static const int _sampleRate = 22050;
  static const int _bitsPerSample = 16;
  static const int _durationSec = 4;

  static final Map<String, double> _noteFrequencies = {
    'C': 130.81, 'C#': 138.59, 'Db': 138.59,
    'D': 146.83, 'D#': 155.56, 'Eb': 155.56,
    'E': 164.81, 'F': 174.61, 'F#': 185.00,
    'Gb': 185.00, 'G': 196.00, 'G#': 207.65,
    'Ab': 207.65, 'A': 220.00, 'A#': 233.08,
    'Bb': 233.08, 'B': 246.94,
  };

  static String? _lastKey;
  static AudioSource? _cachedSource;

  static double _getRootFrequency(String? key) {
    if (key == null || key.isEmpty) return 130.81;
    final note = key.replaceAll(RegExp(r'[0-9]'), '').trim();
    return _noteFrequencies[note] ?? 130.81;
  }

  static Uint8List _generatePadWav(double rootFreq) {
    final numSamples = _sampleRate * _durationSec;
    final dataSize = numSamples * 2;
    final buffer = ByteData(44 + dataSize);

    // WAV header — must match the layout used by ClickSynthesizer
    // RIFF header
    buffer.setUint8(0, 0x52); buffer.setUint8(1, 0x49);
    buffer.setUint8(2, 0x46); buffer.setUint8(3, 0x46);
    buffer.setUint32(4, 36 + dataSize, Endian.little);
    buffer.setUint8(8, 0x57); buffer.setUint8(9, 0x41);
    buffer.setUint8(10, 0x56); buffer.setUint8(11, 0x45);
    // fmt chunk
    buffer.setUint8(12, 0x66); buffer.setUint8(13, 0x6D);
    buffer.setUint8(14, 0x74); buffer.setUint8(15, 0x20);
    buffer.setUint32(16, 16, Endian.little);
    buffer.setUint16(20, 1, Endian.little);
    buffer.setUint16(22, 1, Endian.little);
    buffer.setUint32(24, _sampleRate, Endian.little);
    buffer.setUint32(28, _sampleRate * _bitsPerSample ~/ 8, Endian.little);
    buffer.setUint16(32, _bitsPerSample ~/ 8, Endian.little);
    buffer.setUint16(34, _bitsPerSample, Endian.little);
    // data chunk
    buffer.setUint8(36, 0x64); buffer.setUint8(37, 0x61);
    buffer.setUint8(38, 0x74); buffer.setUint8(39, 0x61);
    buffer.setUint32(40, dataSize, Endian.little);

    // Generate pad: fundamental + 3rd + 5th harmonics
    final thirdFreq = rootFreq * 5 / 4;
    final fifthFreq = rootFreq * 3 / 2;
    final lfoFreq = 0.3;

    for (int i = 0; i < numSamples; i++) {
      final t = i / _sampleRate;
      final lerp = i / numSamples;
      final envelope = sin(pi * lerp) * 0.5 + 0.5;
      final lfo = sin(2 * pi * lfoFreq * t) * 0.08 + 1.0;

      double sample = 0.0;
      sample += sin(2 * pi * rootFreq * t) * 0.35;
      sample += sin(2 * pi * thirdFreq * t) * 0.2;
      sample += sin(2 * pi * fifthFreq * t) * 0.15;
      sample += sawWave(2 * pi * rootFreq * t) * 0.15;

      sample *= envelope * lfo * 0.6;
      sample = sample.clamp(-1.0, 1.0);

      final intVal = (sample * 32767).round().clamp(-32768, 32767);
      buffer.setInt16(44 + i * 2, intVal, Endian.little);
    }

    return buffer.buffer.asUint8List();
  }

  static double sawWave(double phase) {
    return 2.0 * ((phase / (2 * pi)) - ((phase / (2 * pi)) + 0.5).floor() + 0.5) - 1.0;
  }

  static Future<AudioSource> createPadSource(String? key) async {
    if (key == _lastKey && _cachedSource != null) return _cachedSource!;

    final rootFreq = _getRootFrequency(key);
    final wavBytes = _generatePadWav(rootFreq);

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/pad_$key.wav');
    await file.writeAsBytes(wavBytes);

    _lastKey = key;
    _cachedSource = AudioSource.uri(Uri.file(file.path));
    return _cachedSource!;
  }

  static void clearCache() {
    _lastKey = null;
    _cachedSource = null;
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

class PerformanceDisplaySettings {
  final double fontSize;
  final double chordSize;
  final double lineSpacing;
  final bool showChords;
  final double brightness;

  const PerformanceDisplaySettings({
    this.fontSize = 24.0,
    this.chordSize = 22.0,
    this.lineSpacing = 1.4,
    this.showChords = true,
    this.brightness = 1.0,
  });

  PerformanceDisplaySettings copyWith({
    double? fontSize,
    double? chordSize,
    double? lineSpacing,
    bool? showChords,
    double? brightness,
  }) => PerformanceDisplaySettings(
    fontSize: fontSize ?? this.fontSize,
    chordSize: chordSize ?? this.chordSize,
    lineSpacing: lineSpacing ?? this.lineSpacing,
    showChords: showChords ?? this.showChords,
    brightness: brightness ?? this.brightness,
  );
}

final performanceDisplaySettingsProvider = StateNotifierProvider<PerformanceDisplayNotifier, PerformanceDisplaySettings>((ref) {
  return PerformanceDisplayNotifier();
});

class PerformanceDisplayNotifier extends StateNotifier<PerformanceDisplaySettings> {
  PerformanceDisplayNotifier() : super(const PerformanceDisplaySettings());

  void setFontSize(double size) {
    state = state.copyWith(fontSize: size.clamp(14.0, 56.0));
  }

  void toggleChords() {
    state = state.copyWith(showChords: !state.showChords);
  }

  void setBrightness(double value) {
    state = state.copyWith(brightness: value.clamp(0.3, 1.0));
  }
}

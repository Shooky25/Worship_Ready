import 'dart:async';
import 'package:just_audio/just_audio.dart';
import 'click_synthesizer.dart';

class MetronomeEngine {
  AudioPlayer? _accentPlayer;
  AudioPlayer? _clickPlayer;

  bool _isPlaying = false;
  int _bpm = 120;
  int _beatsPerMeasure = 4;
  int _currentBeat = 0;

  Timer? _loopTimer;
  final Stopwatch _stopwatch = Stopwatch();

  Function(int currentBeat)? onTick;

  bool get isPlaying => _isPlaying;
  int get bpm => _bpm;
  int get currentBeat => _currentBeat;

  Future<void> init() async {
    _accentPlayer = AudioPlayer();
    _clickPlayer = AudioPlayer();
    final accentSource = await ClickSynthesizer.createAccentSource();
    final clickSource = await ClickSynthesizer.createClickSource();
    await _accentPlayer!.setAudioSource(accentSource);
    await _clickPlayer!.setAudioSource(clickSource);
    await _accentPlayer!.load();
    await _clickPlayer!.load();
  }

  void configure(int bpm, String timeSignature) {
    _bpm = bpm;
    _beatsPerMeasure = int.tryParse(timeSignature.split('/').first) ?? 4;
  }

  void start() {
    if (_isPlaying) return;
    _isPlaying = true;
    _currentBeat = 0;
    _stopwatch.reset();
    _stopwatch.start();
    _runEngineLoop();
  }

  void stop() {
    _isPlaying = false;
    _stopwatch.stop();
    _loopTimer?.cancel();
    _currentBeat = 0;
  }

  void _runEngineLoop() {
    if (!_isPlaying) return;

    final double microPerBeat = (60.0 / _bpm) * 1000000.0;
    final double nextTarget = (_currentBeat + 1) * microPerBeat;

    void tick() {
      if (!_isPlaying) return;

      final double now = _stopwatch.elapsedMicroseconds.toDouble();
      if (now >= nextTarget) {
        _executeClick();
        _loopTimer = Timer(Duration.zero, _runEngineLoop);
        return;
      }

      final timeTillNext = nextTarget - now;
      final wait = timeTillNext > 1000
          ? Duration(microseconds: (timeTillNext / 2).round())
          : const Duration(microseconds: 200);

      _loopTimer = Timer(wait, tick);
    }

    tick();
  }

  void _executeClick() {
    if (_currentBeat == 0) {
      _accentPlayer?.stop().then((_) => _accentPlayer?.play());
    } else {
      _clickPlayer?.stop().then((_) => _clickPlayer?.play());
    }

    onTick?.call(_currentBeat);

    _currentBeat = (_currentBeat + 1) % _beatsPerMeasure;
  }

  void dispose() {
    stop();
    _accentPlayer?.dispose();
    _clickPlayer?.dispose();
  }
}

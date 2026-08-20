import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audio_service/audio_service.dart';
import 'core/audio/song_audio_handler.dart';
import 'app.dart';

late SongAudioHandler audioHandler;

void main() async {
  runZonedGuarded<Future<void>>(() async {
    WidgetsFlutterBinding.ensureInitialized();

    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF121212),
      systemNavigationBarIconBrightness: Brightness.light,
    ));

    audioHandler = await AudioService.init<SongAudioHandler>(
      builder: () => SongAudioHandler(),
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.worshipready.audio',
        androidNotificationChannelName: 'WorshipReady Playback',
        androidNotificationOngoing: true,
        androidStopForegroundOnPause: true,
        androidNotificationIcon: 'mipmap/ic_launcher',
      ),
    );
    runApp(const ProviderScope(child: WorshipReadyApp()));
  }, (error, stackTrace) {
    debugPrint('Uncaught error: $error\n$stackTrace');
  });
}

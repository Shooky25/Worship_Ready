import 'package:audio_service/audio_service.dart';

class SongAudioHandler extends BaseAudioHandler with QueueHandler, SeekHandler {
  void setMediaItem({
    required String title,
    String? artist,
    String? album,
  }) {
    mediaItem.add(MediaItem(
      id: 'worship_ready_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      artist: artist ?? 'WorshipReady',
      album: album ?? 'WorshipReady',
    ));
  }

  void setPlaybackState({
    required bool isPlaying,
    required Duration position,
    Duration? duration,
  }) {
    playbackState.add(PlaybackState(
      controls: [
        MediaControl.skipToPrevious,
        if (isPlaying) MediaControl.pause else MediaControl.play,
        MediaControl.skipToNext,
        MediaControl.stop,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
      },
      androidCompactActionIndices: const [0, 1, 2],
      processingState: AudioProcessingState.ready,
      playing: isPlaying,
      updatePosition: position,
      bufferedPosition: duration ?? Duration.zero,
      speed: 1.0,
    ));
  }

  void notifyStopped() {
    playbackState.add(PlaybackState(
      controls: [
        MediaControl.skipToPrevious,
        MediaControl.play,
        MediaControl.skipToNext,
        MediaControl.stop,
      ],
      processingState: AudioProcessingState.ready,
      playing: false,
      updatePosition: Duration.zero,
    ));
  }
}

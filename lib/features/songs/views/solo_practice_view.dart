import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../sync/providers/sync_provider.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/providers.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../stage/widgets/chord_lyric_display.dart';
import '../../stage/widgets/section_timeline.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';

class SoloPracticeView extends ConsumerStatefulWidget {
  final int songId;
  const SoloPracticeView({super.key, required this.songId});

  @override
  ConsumerState<SoloPracticeView> createState() => _SoloPracticeViewState();
}

class _SoloPracticeViewState extends ConsumerState<SoloPracticeView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAndPlay();
    });
  }

  Future<void> _loadAndPlay() async {
    final dao = ref.read(songsDaoProvider);
    final song = await dao.getSongById(widget.songId);
    if (song != null && mounted) {
      ref.read(syncProvider.notifier).playSingleSong(song);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(syncProvider);
    final notifier = ref.read(syncProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppTheme.deepNavy,
        title: Text(state.songTitle ?? 'Practice', style: const TextStyle(fontSize: 15)),
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              notifier.stopPlayback();
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (state.hasSections)
            SectionTimeline(
              sections: state.sections,
              activeSectionIndex: state.activeSectionIndex,
              sectionLoopId: state.sectionLoopId,
              onTapSection: notifier.jumpToSection,
            ),
          Expanded(
            child: Center(
              child: state.hasSections
                  ? ChordLyricDisplay(
                      key: ValueKey('${state.activeSectionIndex}'),
                      section: state.activeSection,
                      transpose: state.transpose,
                      songKey: state.songKey,
                      fontSize: state.fontSize,
                      lyricsOnly: state.lyricsOnly,
                    )
                  : const Text('No sections', style: TextStyle(color: AppTheme.textTertiary)),
            ),
          ),
          _buildTransport(state, notifier),
        ],
      ),
    );
  }

  Widget _buildTransport(SyncState state, SyncNotifier notifier) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.deepNavy,
        border: const Border(top: BorderSide(color: AppColors.divider, width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Section loop
          IconButton(
            icon: Icon(
              Icons.repeat,
              color: state.sectionLoopId != null ? AppTheme.accentGold : AppColors.textTertiary,
            ),
            onPressed: () {
              HapticHelper.selection();
              final section = state.activeSection;
              if (section != null) {
                notifier.toggleSectionLoop(
                  state.sectionLoopId == section.id ? null : section.id,
                );
              }
            },
          ),
          const SizedBox(width: 8),
          // Play/Pause
          GestureDetector(
            onTap: () {
              HapticHelper.medium();
              notifier.togglePlayback();
            },
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: state.scrollMode ? const Color(0xFF69F0AE) : AppTheme.accentGold,
              ),
              child: Icon(
                state.isPlaying
                    ? Icons.pause
                    : state.isCountIn
                        ? Icons.stop
                        : Icons.play_arrow,
                color: Colors.black,
                size: 32,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Backing track volume (if available)
          if (state.backingTrackVolume > 0)
            IconButton(
              icon: Icon(Icons.audiotrack, color: Colors.green, size: 22),
              onPressed: () {
                final vol = state.backingTrackVolume;
                if (vol > 0) {
                  notifier.setBackingTrackVolume(vol > 0.5 ? 0.0 : 0.5);
                } else {
                  notifier.setBackingTrackVolume(0.5);
                }
              },
            ),
        ],
      ),
    );
  }
}

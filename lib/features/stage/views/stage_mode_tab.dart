import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens/app_spacing.dart';
import '../../../core/theme/tokens/app_radius.dart';
import '../../../core/theme/tokens/app_typography.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../core/widgets/tap_spring.dart';
import '../../sync/providers/sync_provider.dart';
import '../../../core/database/app_database.dart';
import '../widgets/chord_lyric_display.dart';
import '../widgets/stage_transport_controls.dart';
import '../widgets/section_timeline.dart';

class StageModeTab extends ConsumerStatefulWidget {
  final int? setlistId;

  const StageModeTab({super.key, this.setlistId});

  @override
  ConsumerState<StageModeTab> createState() => _StageModeTabState();
}

class _StageModeTabState extends ConsumerState<StageModeTab>
    with WidgetsBindingObserver {
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    final notifier = ref.read(syncProvider.notifier);
    if (lifecycle == AppLifecycleState.paused) {
      if (ref.read(syncProvider).isPlaying) notifier.stopPlayback();
    }
  }

  @override
  void didUpdateWidget(StageModeTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.setlistId != null && widget.setlistId != oldWidget.setlistId) {
      _loaded = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(syncProvider);
    final notifier = ref.read(syncProvider.notifier);

    ref.listen<bool>(syncProvider.select((s) => s.isPlaying), (_, isPlaying) {
      if (isPlaying) {
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      } else {
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      }
    });

    if (!_loaded && widget.setlistId != null) {
      _loaded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifier.loadSetlist(widget.setlistId!);
      });
    }

    if (state.activeSetlistId == null) {
      return _buildEmptyState();
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Region 1: Top Header ──
            _buildHeader(state),

            // ── Region 2: Section Identifier ──
            if (state.hasSections)
              _buildSectionIdentifier(state),

            // ── Region 3: Lyrics ──
            Expanded(
              flex: 7,
              child: state.hasSections
                  ? _buildLyrics(state)
                  : Center(
                      child: Text('No song sections',
                          style: AppTypography.bodyMedium.copyWith(color: AppColors.textTertiary)),
                    ),
            ),

            // ── Region 4: Section Navigator (scrollable) ──
            if (state.hasSections)
              SectionTimeline(
                sections: state.sections,
                activeSectionIndex: state.activeSectionIndex,
                sectionLoopId: state.sectionLoopId,
                onTapSection: (i) => ref.read(syncProvider.notifier).jumpToSection(i),
              ),

            // ── Region 5: Transport Controls ──
            const StageTransportControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(SyncState state) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.songTitle ?? 'Stage Mode',
                  style: AppTypography.titleMedium.copyWith(color: AppColors.textPrimary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (state.songArtist != null && state.songArtist!.isNotEmpty)
                  Text(
                    state.songArtist!,
                    style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          if (state.songKey != null && state.songKey!.isNotEmpty)
            _InfoBadge(label: state.songKey!, color: AppColors.accent),
          const SizedBox(width: AppSpacing.xs),
          _InfoBadge(label: '${state.currentBpm}', color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.xs),
          TapSpring(
            scaleDown: 0.9,
            onTap: () {
              HapticHelper.light();
              ref.read(syncProvider.notifier).stopPlayback();
              SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
              ref.read(activeStageSetlistIdProvider.notifier).state = null;
              ref.read(currentTabIndexProvider.notifier).state = 0;
            },
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.surfaceHigh,
                borderRadius: BorderRadius.circular(AppRadius.xs),
              ),
              child: const Icon(Icons.close_rounded, color: AppColors.textSecondary, size: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionIdentifier(SyncState state) {
    final section = state.activeSection;
    final name = section?.name.isNotEmpty == true ? section!.name : 'Section ${state.activeSectionIndex + 1}';
    final color = AppColors.sectionColor(section?.name ?? '');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Text(
        name.toUpperCase(),
        style: AppTypography.labelSmall.copyWith(
          color: color,
          letterSpacing: 2,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildLyrics(SyncState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: ChordLyricDisplay(
        section: state.activeSection,
        transpose: state.transpose,
        songKey: state.songKey,
        fontSize: state.fontSize,
        lyricsOnly: state.lyricsOnly,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              const SizedBox(height: 48),
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.outline, width: 0.5),
                ),
                child: const Icon(Icons.stadium_rounded, size: 28, color: AppColors.textTertiary),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Stage Mode', style: AppTypography.headlineMedium.copyWith(color: AppColors.textPrimary)),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Select a setlist or start with a single song.',
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(color: AppColors.textTertiary),
              ),
              const SizedBox(height: AppSpacing.xl),
              _buildSetlistSelector(),
              const SizedBox(height: AppSpacing.xl),
              _buildRecentSongs(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSetlistSelector() {
    final setlistsAsync = ref.watch(setlistsProvider);

    return setlistsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.accent, strokeWidth: 2)),
      error: (err, _) => Center(
        child: Text('Error: $err', style: AppTypography.bodySmall.copyWith(color: AppColors.error)),
      ),
      data: (setlists) {
        if (setlists.isEmpty) return const SizedBox.shrink();

        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.glassBorder, width: 0.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xs),
                child: Text(
                  'SETLISTS',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textTertiary,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              ...setlists.map((s) => TapSpring(
                onTap: () {
                  HapticHelper.light();
                  ref.read(syncProvider.notifier).loadSetlist(s.id);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md, vertical: 12),
                  child: Row(
                    children: [
                      Icon(Icons.queue_music_rounded, size: 18, color: AppColors.textTertiary),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(s.name,
                            style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary)),
                      ),
                      Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textTertiary),
                    ],
                  ),
                ),
              )),
              const SizedBox(height: AppSpacing.xs),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRecentSongs() {
    final songsDao = ref.read(songsDaoProvider);

    return FutureBuilder<List<Song>>(
      future: songsDao.getAllSongs(),
      builder: (context, snapshot) {
        final songs = snapshot.data;
        if (songs == null || songs.isEmpty) return const SizedBox.shrink();

        final recent = songs.where((s) => s.usageCount > 0).toList()
          ..sort((a, b) => b.usageCount.compareTo(a.usageCount));
        final display = recent.isNotEmpty ? recent.take(6).toList() : songs.take(6).toList();

        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.glassBorder, width: 0.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xs),
                child: Text(
                  'START WITH A SONG',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textTertiary,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              ...display.map((song) => TapSpring(
                onTap: () {
                  HapticHelper.light();
                  ref.read(syncProvider.notifier).playSingleSong(song);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppRadius.xs),
                          gradient: LinearGradient(
                            colors: AppColors.songKeyGradient(song.musicalKey),
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: song.musicalKey != null && song.musicalKey!.isNotEmpty
                            ? Center(
                                child: Text(
                                  song.musicalKey!,
                                  style: AppTypography.labelSmall.copyWith(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              )
                            : const Icon(Icons.music_note, color: AppColors.textTertiary, size: 14),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              song.title,
                              style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (song.artist != null && song.artist!.isNotEmpty)
                              Text(
                                song.artist!,
                                style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                      Icon(Icons.play_circle_outline_rounded, size: 20, color: AppColors.accent),
                    ],
                  ),
                ),
              )),
              const SizedBox(height: AppSpacing.xs),
            ],
          ),
        );
      },
    );
  }
}

class _InfoBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _InfoBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(label, style: AppTypography.labelMedium.copyWith(color: color)),
    );
  }
}

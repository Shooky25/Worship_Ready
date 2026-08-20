import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens/app_radius.dart';
import '../../../core/theme/tokens/app_spacing.dart';
import '../../../core/theme/tokens/app_typography.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../sync/providers/sync_provider.dart';

class StageTransportControls extends ConsumerStatefulWidget {
  const StageTransportControls({super.key});

  @override
  ConsumerState<StageTransportControls> createState() => _StageTransportControlsState();
}

class _StageTransportControlsState extends ConsumerState<StageTransportControls> {
  final List<DateTime> _tapTimes = [];

  void _tapTempo() {
    final now = DateTime.now();
    _tapTimes.add(now);
    while (_tapTimes.length > 8) _tapTimes.removeAt(0);
    if (_tapTimes.length < 2) return;
    final intervals = <double>[];
    for (int i = 1; i < _tapTimes.length; i++) {
      intervals.add(_tapTimes[i].difference(_tapTimes[i - 1]).inMilliseconds.toDouble());
    }
    final avgInterval = intervals.reduce((a, b) => a + b) / intervals.length;
    if (avgInterval <= 0) return;
    ref.read(syncProvider.notifier).setBpm((60000.0 / avgInterval).round());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(syncProvider);
    final notifier = ref.read(syncProvider.notifier);

    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.glassBorder, width: 0.5)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: [
          // Play / Pause (left)
          GestureDetector(
            onTap: () {
              HapticHelper.medium();
              notifier.togglePlayback();
            },
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [AppColors.accent, AppColors.accentDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.25),
                    blurRadius: 10,
                    spreadRadius: 0.5,
                  ),
                ],
              ),
              child: Icon(
                state.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: AppColors.background,
                size: 26,
              ),
            ),
          ),
          const Spacer(),
          // Transpose (right)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _transposeButton(
                icon: Icons.remove,
                onTap: () {
                  HapticHelper.light();
                  notifier.setTranspose(state.transpose - 1);
                },
              ),
              SizedBox(
                width: 36,
                child: Text(
                  state.transpose >= 0 ? '+${state.transpose}' : '${state.transpose}',
                  textAlign: TextAlign.center,
                  style: AppTypography.labelLarge.copyWith(
                    color: state.transpose == 0 ? AppColors.textTertiary : AppColors.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              _transposeButton(
                icon: Icons.add,
                onTap: () {
                  HapticHelper.light();
                  notifier.setTranspose(state.transpose + 1);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _transposeButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: AppColors.surfaceHigh,
          borderRadius: BorderRadius.circular(AppRadius.xs),
        ),
        child: Icon(icon, color: AppColors.textSecondary, size: 14),
      ),
    );
  }
}

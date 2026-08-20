import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../live/providers/live_session_provider.dart';
import 'app_rail_item.dart';

class AppRail extends ConsumerWidget {
  final int currentIndex;
  final void Function(int) onDestinationSelected;

  const AppRail({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(liveSessionProvider);
    final isLiveActive = session.isActive;

    return Container(
      width: 68,
      color: AppColors.surfaceRail,
      child: Column(
        children: [
          const SizedBox(height: 8),
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.music_note_rounded, color: Colors.white, size: 16),
          ),
          const SizedBox(height: 24),
          AppRailItem(
            icon: Icons.home_outlined,
            activeIcon: Icons.home_rounded,
            label: 'Home',
            isActive: currentIndex == 0,
            onTap: () => onDestinationSelected(0),
          ),
          AppRailItem(
            icon: Icons.library_music_outlined,
            activeIcon: Icons.library_music_rounded,
            label: 'Songs',
            isActive: currentIndex == 1,
            onTap: () => onDestinationSelected(1),
          ),
          AppRailItem(
            icon: Icons.calendar_today_outlined,
            activeIcon: Icons.calendar_today_rounded,
            label: 'Services',
            isActive: currentIndex == 2,
            onTap: () => onDestinationSelected(2),
          ),
          AppRailItem(
            icon: isLiveActive ? Icons.broadcast_on_home_rounded : Icons.sensors_outlined,
            activeIcon: isLiveActive ? Icons.broadcast_on_home_rounded : Icons.sensors_rounded,
            label: 'Live',
            isActive: currentIndex == 3,
            onTap: () => onDestinationSelected(3),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => onDestinationSelected(4),
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              child: Container(
                width: 26,
                height: 26,
                decoration: const BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person_rounded, color: AppColors.accentOnFill, size: 15),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

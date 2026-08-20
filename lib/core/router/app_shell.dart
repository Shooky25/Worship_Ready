import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drift/drift.dart' show Value;
import '../../../core/database/app_database.dart';
import '../../../core/providers/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens/app_typography.dart';
import '../../../core/theme/tokens/app_spacing.dart';
import '../../../core/theme/tokens/app_radius.dart';
import '../../features/live/providers/live_session_provider.dart';


const double _sidebarWidth = 240;

class MainNavigationShell extends ConsumerStatefulWidget {
  final StatefulNavigationShell navigationShell;

  const MainNavigationShell({super.key, required this.navigationShell});

  @override
  ConsumerState<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends ConsumerState<MainNavigationShell>
    with SingleTickerProviderStateMixin {
  bool _isSidebarOpen = false;
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(-1, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _openSidebar() {
    setState(() => _isSidebarOpen = true);
    _animationController.forward();
  }

  void _closeSidebar() {
    _animationController.reverse().then((_) {
      if (mounted) setState(() => _isSidebarOpen = false);
    });
  }

  void _selectDestination(int index) {
    _closeSidebar();
    widget.navigationShell.goBranch(index);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<List<Map<String, dynamic>>>(pendingSongSharesProvider, (prev, next) {
      if (next.isEmpty) return;
      final pending = next.last;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showShareAcceptDialog(pending);
      });
    });

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_isSidebarOpen) {
          _closeSidebar();
        } else {
          _showExitDialog(context);
        }
      },
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerUp: (_) => FocusManager.instance.primaryFocus?.unfocus(),
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: Stack(
            children: [
              widget.navigationShell,
              if (!_isSidebarOpen)
                Positioned(
                  left: 4,
                  top: MediaQuery.of(context).padding.top + 8,
                  child: GestureDetector(
                    onTap: _openSidebar,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.surface1.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: const Icon(
                        Icons.menu_rounded,
                        color: AppColors.textSecondary,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              if (_isSidebarOpen || _animationController.value > 0)
                GestureDetector(
                  onTap: _closeSidebar,
                  child: AnimatedOpacity(
                    opacity: _isSidebarOpen ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: Container(color: AppColors.scrim),
                  ),
                ),
              if (_isSidebarOpen || _animationController.value > 0)
                SlideTransition(
                  position: _slideAnimation,
                  child: SizedBox(
                    width: _sidebarWidth,
                    child: _SidebarContent(
                      currentIndex: widget.navigationShell.currentIndex,
                      onSelect: _selectDestination,
                      onClose: _closeSidebar,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showShareAcceptDialog(Map<String, dynamic> songData) async {
    final title = songData['title'] as String? ?? 'Unknown';
    final artist = songData['artist'] as String?;

    final accepted = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Song Shared'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('A band member shared a song:'),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            if (artist != null && artist.isNotEmpty)
              Text(artist, style: TextStyle(color: AppColors.textTertiary)),
            const SizedBox(height: 16),
            const Text('Accept this song?', style: TextStyle(fontSize: 14)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Decline'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Accept', style: TextStyle(color: AppColors.accent)),
          ),
        ],
      ),
    );

    if (!mounted) return;

    if (accepted == true) {
      try {
        final dao = ref.read(songsDaoProvider);
        final sections = songData['sections'] as String? ?? '[]';
        await dao.insertSong(SongsCompanion.insert(
          title: title,
          artist: Value<String?>(artist),
          musicalKey: Value<String?>(songData['musicalKey'] as String?),
          defaultBpm: Value(songData['defaultBpm'] as int? ?? 120),
          timeSignature: Value(songData['timeSignature'] as String? ?? '4/4'),
          barsPerLine: Value(songData['barsPerLine'] as int? ?? 4),
          sections: Value(sections),
        ));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('"$title" added to your songs')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to save song: $e')),
          );
        }
      }
    }

    if (!mounted) return;

    final pending = List<Map<String, dynamic>>.from(
      ref.read(pendingSongSharesProvider),
    );
    pending.removeWhere((p) => identical(p, songData));
    ref.read(pendingSongSharesProvider.notifier).state = pending;
  }

  void _showExitDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Exit WorshipReady?'),
        content: const Text('Are you sure you want to close the application?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              SystemNavigator.pop();
            },
            child: const Text('Exit', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

class _SidebarContent extends ConsumerWidget {
  final int currentIndex;
  final void Function(int) onSelect;
  final VoidCallback onClose;

  const _SidebarContent({
    required this.currentIndex,
    required this.onSelect,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(liveSessionProvider);
    final isLiveActive = session.isActive;

    return Container(
      width: _sidebarWidth,
      color: AppColors.surface1,
      child: Column(
        children: [
          SizedBox(height: MediaQuery.of(context).padding.top + 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.music_note_rounded, color: Colors.white, size: 16),
                ),
                const SizedBox(width: 10),
                Text('WorshipReady',
                    style: AppTypography.titleMedium.copyWith(color: AppColors.textPrimary)),
                const Spacer(),
                GestureDetector(
                  onTap: onClose,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: const Icon(Icons.close_rounded, color: AppColors.textSecondary, size: 18),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _NavItem(
            icon: Icons.home_outlined,
            activeIcon: Icons.home_rounded,
            label: 'Home',
            isActive: currentIndex == 0,
            onTap: () => onSelect(0),
          ),
          _NavItem(
            icon: Icons.library_music_outlined,
            activeIcon: Icons.library_music_rounded,
            label: 'Songs',
            isActive: currentIndex == 1,
            onTap: () => onSelect(1),
          ),
          _NavItem(
            icon: Icons.calendar_today_outlined,
            activeIcon: Icons.calendar_today_rounded,
            label: 'Services',
            isActive: currentIndex == 2,
            onTap: () => onSelect(2),
          ),
          _NavItem(
            icon: isLiveActive ? Icons.broadcast_on_home_rounded : Icons.sensors_outlined,
            activeIcon: isLiveActive ? Icons.broadcast_on_home_rounded : Icons.sensors_rounded,
            label: 'Live',
            isActive: currentIndex == 3,
            onTap: () => onSelect(3),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => onSelect(4),
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: _sidebarWidth,
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: const BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person_rounded, color: AppColors.accentOnFill, size: 15),
                  ),
                  const SizedBox(width: 10),
                  Text('Profile',
                      style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData? activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: _sidebarWidth,
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        color: isActive ? AppColors.accentMuted : Colors.transparent,
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isActive ? AppColors.accent.withValues(alpha: 0.15) : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(
                isActive ? (activeIcon ?? icon) : icon,
                size: 20,
                color: isActive ? AppColors.accent : AppColors.textMuted,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: AppTypography.bodyMedium.copyWith(
                color: isActive ? AppColors.accent : AppColors.textSecondary,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

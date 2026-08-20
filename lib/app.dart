import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/tokens/app_radius.dart';
import 'core/providers/providers.dart';
import 'features/home/views/home_tab.dart';
import 'features/songs/views/songs_tab.dart';
import 'features/stage/views/stage_mode_tab.dart';
import 'features/profile/views/profile_tab.dart';
import 'core/services/onboarding_service.dart';

class WorshipReadyApp extends StatelessWidget {
  const WorshipReadyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WorshipReady',
      theme: AppTheme.dark,
      home: const MainNavigationShell(),
    );
  }
}

class MainNavigationShell extends ConsumerStatefulWidget {
  const MainNavigationShell({super.key});

  @override
  ConsumerState<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends ConsumerState<MainNavigationShell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      OnboardingService.showIfNeeded(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(currentTabIndexProvider);
    final setlistId = ref.watch(activeStageSetlistIdProvider);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isTablet = screenWidth >= 720;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _showExitDialog(context);
      },
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerUp: (_) => FocusManager.instance.primaryFocus?.unfocus(),
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: Row(
            children: [
              if (isTablet)
                NavigationRail(
                  selectedIndex: currentIndex,
                  onDestinationSelected: (i) =>
                      ref.read(currentTabIndexProvider.notifier).state = i,
                  backgroundColor: AppColors.surfaceLow,
                  indicatorColor: AppColors.accent.withValues(alpha: 0.1),
                  labelType: NavigationRailLabelType.all,
                  leading: Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 16),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                      ),
                      child: const Icon(Icons.music_note_rounded, color: Color(0xFF1A1200), size: 16),
                    ),
                  ),
                  destinations: const [
                    NavigationRailDestination(icon: Icon(Icons.home_rounded, size: 22), selectedIcon: Icon(Icons.home_rounded, size: 22), label: Text('Home')),
                    NavigationRailDestination(icon: Icon(Icons.library_music_rounded, size: 22), selectedIcon: Icon(Icons.library_music_rounded, size: 22), label: Text('Songs')),
                    NavigationRailDestination(icon: Icon(Icons.play_circle_outline_rounded, size: 22), selectedIcon: Icon(Icons.play_circle_filled_rounded, size: 22), label: Text('Stage')),
                    NavigationRailDestination(icon: Icon(Icons.person_outline_rounded, size: 22), selectedIcon: Icon(Icons.person_rounded, size: 22), label: Text('Profile')),
                  ],
                ),
              Expanded(
                child: IndexedStack(
                  index: currentIndex,
                  children: [
                    RepaintBoundary(child: const HomeTab()),
                    RepaintBoundary(child: const SongsTab()),
                    RepaintBoundary(child: StageModeTab(setlistId: setlistId)),
                    RepaintBoundary(child: const ProfileTab()),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: isTablet
              ? null
              : Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFF0D0F17),
                    border: Border(top: BorderSide(color: AppColors.outline, width: 0.5)),
                  ),
                  child: SafeArea(
                    child: NavigationBar(
                      selectedIndex: currentIndex,
                      onDestinationSelected: (i) =>
                          ref.read(currentTabIndexProvider.notifier).state = i,
                      backgroundColor: Colors.transparent,
                      surfaceTintColor: Colors.transparent,
                      elevation: 0,
                      height: 64,
                      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                      destinations: const [
                        NavigationDestination(
                          icon: Icon(Icons.home_outlined, size: 22),
                          selectedIcon: Icon(Icons.home_rounded, size: 22),
                          label: 'Home',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.library_music_outlined, size: 22),
                          selectedIcon: Icon(Icons.library_music_rounded, size: 22),
                          label: 'Songs',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.play_circle_outline_rounded, size: 22),
                          selectedIcon: Icon(Icons.play_circle_filled_rounded, size: 22),
                          label: 'Stage',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.person_outline_rounded, size: 22),
                          selectedIcon: Icon(Icons.person_rounded, size: 22),
                          label: 'Profile',
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  void _showExitDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Exit WorshipReady?'),
        content: const Text('Are you sure you want to close the app?'),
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

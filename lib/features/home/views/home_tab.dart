import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math' as math;
import '../../../core/database/app_database.dart';
import '../../../core/network/band_connect_service.dart';
import '../../../core/providers/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens/app_spacing.dart';
import '../../../core/theme/tokens/app_radius.dart';
import '../../../core/theme/tokens/app_typography.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../core/utils/app_page_route.dart';
import '../../setlists/views/setlist_editor_view.dart';
import '../../setlists/views/setlist_detail_view.dart';
import '../../songs/views/text_song_editor_view.dart';
import '../../connect/widgets/host_session_sheet.dart';
import '../../connect/widgets/scan_join_sheet.dart';
import '../../service_flow/views/service_flow_tab.dart';
import '../../../core/widgets/tap_spring.dart';

final _setlistsProvider = FutureProvider.autoDispose<List<Setlist>>((ref) {
  return ref.watch(setlistsDaoProvider).getAllSetlists();
});

class HomeTab extends ConsumerWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final netState = ref.watch(connectionStateProvider);
    final setlistsAsync = ref.watch(_setlistsProvider);
    final memberCount = ref.watch(connectedMembersCountProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── Top Nav Bar ──
            SliverToBoxAdapter(child: _TopNavBar()),

            // ── Band Connection Status Card ──
            SliverToBoxAdapter(
              child: _BandConnectionCard(
                isConnected: netState == NetConnectionState.connected,
                service: ref.watch(connectionServiceProvider),
                memberCount: memberCount,
                onHost: () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => const HostSessionSheet(),
                ),
                onJoin: () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => const ScanJoinSheet(),
                ),
              ),
            ),

            // ── Quick Actions ──
            SliverToBoxAdapter(child: _QuickActions()),

            // ── Today Section ──
            SliverToBoxAdapter(child: _TodaySection()),

            // ── Recent Setlists ──
            SliverToBoxAdapter(child: _RecentSetlistsHeader()),

            setlistsAsync.when(
              loading: () => const SliverToBoxAdapter(child: SizedBox()),
              error: (e, _) => SliverToBoxAdapter(child: SizedBox()),
              data: (setlists) {
                if (setlists.isEmpty) {
                  return SliverToBoxAdapter(child: _EmptySetlists());
                }
                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
                  sliver: SliverList.separated(
                    itemCount: setlists.take(5).length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final setlist = setlists[index];
                      return _SetlistTile(
                        setlist: setlist,
                        onTap: () {
                          Navigator.push(
                            context,
                            AppPageRoute(page: SetlistDetailView(setlistId: setlist.id)),
                          ).then((_) => ref.invalidate(_setlistsProvider));
                        },
                      );
                    },
                  ),
                );
              },
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }
}

// ── Top Navigation Bar ──
class _TopNavBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Good morning' : hour < 17 ? 'Good afternoon' : 'Good evening';

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.pageHorizontal, 16, AppSpacing.pageHorizontal, 0),
      child: Row(
        children: [
          // App icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: const Center(
              child: Icon(Icons.music_note_rounded, color: AppColors.accent, size: 22),
            ),
          ),
          const SizedBox(width: 12),
          // Greeting
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(greeting, style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: 2),
                Text('WorshipReady', style: AppTypography.headlineSmall.copyWith(color: AppColors.textPrimary)),
                Text('Ready to make today count', style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary, fontSize: 11)),
              ],
            ),
          ),
          // Profile avatar — taps to Profile tab
          GestureDetector(
            onTap: () {
              HapticHelper.light();
              ProviderScope.containerOf(context).read(currentTabIndexProvider.notifier).state = 3;
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.accentMuted,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.accent.withValues(alpha: 0.3), width: 1.5),
              ),
              child: const Center(
                child: Icon(Icons.person_rounded, color: AppColors.accent, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Band Connection Status Card ──
class _BandConnectionCard extends StatelessWidget {
  final bool isConnected;
  final BandConnectService service;
  final int memberCount;
  final VoidCallback onHost;
  final VoidCallback onJoin;

  const _BandConnectionCard({
    required this.isConnected,
    required this.service,
    required this.memberCount,
    required this.onHost,
    required this.onJoin,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.pageHorizontal, 20, AppSpacing.pageHorizontal, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Green dot
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                // Title
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Band Connection',
                        style: AppTypography.titleMedium.copyWith(color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Connect your band on the same Wi-Fi. No internet needed.',
                        style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                // Wi-Fi arcs decorative element
                SizedBox(
                  width: 48,
                  height: 48,
                  child: CustomPaint(
                    painter: _WifiArcsPainter(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: AppColors.gradientAccent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: isConnected ? null : onHost,
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.wifi_tethering_rounded, size: 18, color: Color(0xFF1A1200)),
                              const SizedBox(width: 8),
                              Text(
                                'Host Band',
                                style: AppTypography.labelLarge.copyWith(
                                  color: const Color(0xFF1A1200),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.outline, width: 1),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: isConnected ? null : onJoin,
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.qr_code_scanner_rounded, size: 18, color: AppColors.accent),
                              const SizedBox(width: 8),
                              Text(
                                'Scan & Join',
                                style: AppTypography.labelLarge.copyWith(
                                  color: AppColors.accent,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Wi-Fi Arcs painter ──
class _WifiArcsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Concentric arcs
    final arcPaint = Paint()
      ..color = AppColors.textTertiary.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (double radius = 8; radius <= 20; radius += 6) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi * 0.8,
        math.pi * 0.6,
        false,
        arcPaint,
      );
    }

    // Central glowing dot
    final dotPaint = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 3, dotPaint);

    // Glow effect
    final glowPaint = Paint()
      ..color = AppColors.accent.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 6, glowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── Quick Actions ──
class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.pageHorizontal, 24, AppSpacing.pageHorizontal, 0),
      child: Column(
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Quick Actions', style: AppTypography.titleMedium.copyWith(color: AppColors.textPrimary)),
            ],
          ),
          const SizedBox(height: 12),
          // 3-column cards
          Row(
            children: [
              Expanded(
                child: _QuickActionCard(
                  gradient: AppColors.gradientAccent,
                  icon: Icons.playlist_add_rounded,
                  label: 'New Setlist',
                  subtext: 'Create a new setlist',
                  onTap: () {
                    HapticHelper.light();
                    Navigator.push(context, AppPageRoute(page: const SetlistEditorView()));
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionCard(
                  gradient: AppColors.gradientAccent,
                  icon: Icons.music_note_rounded,
                  label: 'Add Song',
                  subtext: 'Add a song to library',
                  onTap: () {
                    HapticHelper.light();
                    Navigator.push(context, AppPageRoute(page: const TextSongEditorView()));
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionCard(
                  gradient: AppColors.gradientAccent,
                  icon: Icons.calendar_month_rounded,
                  label: 'New Service',
                  subtext: 'Plan a new service',
                  onTap: () {
                    HapticHelper.light();
                    ProviderScope.containerOf(context).read(currentTabIndexProvider.notifier).state = 2;
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Quick Action Card ──
class _QuickActionCard extends StatelessWidget {
  final LinearGradient gradient;
  final IconData icon;
  final String label;
  final String subtext;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.gradient,
    required this.icon,
    required this.label,
    required this.subtext,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TapSpring(
      scaleDown: 0.96,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white.withValues(alpha: 0.9), size: 24),
            const SizedBox(height: 12),
            Text(
              label,
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtext,
              style: AppTypography.bodySmall.copyWith(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 10,
              ),
            ),
            const SizedBox(height: 12),
            // Arrow button
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_forward_rounded, size: 14, color: Colors.white70),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Today Section ──
class _TodaySection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.pageHorizontal, 24, AppSpacing.pageHorizontal, 0),
      child: Column(
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Today', style: AppTypography.titleMedium.copyWith(color: AppColors.textPrimary)),
            ],
          ),
          const SizedBox(height: 12),
          // Event card — taps to Stage tab
          GestureDetector(
            onTap: () {
              HapticHelper.light();
              ProviderScope.containerOf(context).read(currentTabIndexProvider.notifier).state = 2;
            },
            child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              children: [
                // Time column
                Column(
                  children: [
                    Text(
                      '5:00 PM',
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 2,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.outline,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                // Main details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sunday Evening Service',
                        style: AppTypography.titleSmall.copyWith(color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.location_on_outlined, size: 14, color: AppColors.textTertiary),
                          const SizedBox(width: 4),
                          Text(
                            'Main Hall',
                            style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Avatar stack
                      Row(
                        children: [
                          SizedBox(
                            width: 80,
                            height: 24,
                            child: Stack(
                              children: List.generate(4, (i) {
                                final colors = [
                                  AppColors.accent,
                                  AppColors.success,
                                  const Color(0xFF9B7AE8),
                                  const Color(0xFF4ECDC4),
                                ];
                                return Positioned(
                                  left: i * 16.0,
                                  child: Container(
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: colors[i],
                                      shape: BoxShape.circle,
                                      border: Border.all(color: AppColors.surface, width: 2),
                                    ),
                                    child: Center(
                                      child: Text(
                                        String.fromCharCode(65 + i), // A, B, C, D
                                        style: AppTypography.labelSmall.copyWith(
                                          color: Colors.white,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceHigh,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text('+4', style: AppTypography.labelSmall.copyWith(color: AppColors.textSecondary, fontSize: 9)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Time badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.accentMuted,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'In 2h 18m',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ),
        ],
      ),
    );
  }
}

// ── Recent Setlists Header ──
class _RecentSetlistsHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.pageHorizontal, 24, AppSpacing.pageHorizontal, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Recent Setlists', style: AppTypography.titleMedium.copyWith(color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}

// ── Empty setlists ──
class _EmptySetlists extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          children: [
            // Music folder icon with sparkles
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.surfaceHigh,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(
                child: Icon(Icons.library_music_rounded, size: 28, color: AppColors.textTertiary),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'No setlists yet',
              style: AppTypography.titleMedium.copyWith(color: AppColors.textPrimary),
            ),
            const SizedBox(height: 4),
            Text(
              'Create a setlist to organize your songs',
              style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            // Create button
            Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceHigh,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.outline),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    HapticHelper.light();
                    Navigator.push(context, AppPageRoute(page: const SetlistEditorView()));
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_rounded, size: 18, color: AppColors.accent),
                        const SizedBox(width: 8),
                        Text(
                          'Create Setlist',
                          style: AppTypography.labelLarge.copyWith(color: AppColors.accent),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Setlist tile ──
class _SetlistTile extends StatelessWidget {
  final Setlist setlist;
  final VoidCallback onTap;

  const _SetlistTile({required this.setlist, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHigh,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      setlist.name.isNotEmpty ? setlist.name[0].toUpperCase() : '?',
                      style: AppTypography.titleMedium.copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        setlist.name,
                        style: AppTypography.bodyLarge.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${setlist.songCount} song${setlist.songCount == 1 ? '' : 's'}',
                        style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens/app_spacing.dart';
import '../../../core/theme/tokens/app_radius.dart';
import '../../../core/theme/tokens/app_typography.dart';
import '../../../core/widgets/shimmer.dart';
import '../../../core/widgets/tap_spring.dart';
import '../../../core/utils/haptic_helper.dart';
import '../models/profile_data.dart';
import '../providers/profile_provider.dart';

class ProfileTab extends ConsumerStatefulWidget {
  const ProfileTab({super.key});

  @override
  ConsumerState<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends ConsumerState<ProfileTab> {
  bool _editing = false;

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: profileAsync.when(
          loading: () => const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [ShimmerCircle(size: 64), SizedBox(height: AppSpacing.lg), ShimmerBox(width: 140, height: 14)],
            ),
          ),
          error: (e, _) => Center(
            child: Text('Error: $e', style: AppTypography.bodyMedium.copyWith(color: AppColors.error)),
          ),
          data: (profile) => _editing ? _buildEditView(profile) : _buildProfileView(profile),
        ),
      ),
    );
  }

  Widget _buildProfileView(ProfileData profile) {
    final hasInfo = profile.name.isNotEmpty || profile.church.isNotEmpty || profile.instruments.isNotEmpty;
    final avatarLetter = profile.name.isNotEmpty ? profile.name[0].toUpperCase() : '?';

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.xl),
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.outline, width: 0.5),
            ),
            child: Center(
              child: Text(
                avatarLetter,
                style: AppTypography.displayLarge.copyWith(
                  color: AppColors.accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            profile.name.isNotEmpty ? profile.name : 'No name set',
            style: AppTypography.headlineMedium.copyWith(color: AppColors.textPrimary),
          ),
          if (profile.instruments.isNotEmpty || profile.roles.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              [
                if (profile.instruments.isNotEmpty)
                  profile.instruments.first[0].toUpperCase() + profile.instruments.first.substring(1),
                if (profile.roles.isNotEmpty) profile.roles.first,
              ].join(' • '),
              style: AppTypography.bodyMedium.copyWith(color: AppColors.textTertiary),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),

          Row(
            children: [
              _StatCard(label: 'Songs', value: '${profile.name.isNotEmpty ? 0 : 0}'),
              const SizedBox(width: AppSpacing.sm),
              _StatCard(label: 'Services', value: '${profile.name.isNotEmpty ? 0 : 0}'),
              const SizedBox(width: AppSpacing.sm),
              _StatCard(label: 'Practice', value: '0h'),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          if (profile.church.isNotEmpty)
            _SectionCard(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.accentMuted,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: const Icon(Icons.group_rounded, color: AppColors.accent, size: 20),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(profile.church, style: AppTypography.bodyLarge.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
                              ),
                              const SizedBox(width: 6),
                              Text('Connected', style: AppTypography.bodySmall.copyWith(color: AppColors.success)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary, size: 20),
                  ],
                ),
              ),
            ),

          const SizedBox(height: AppSpacing.md),
          _SectionCard(
            child: Column(
              children: [
                _MenuItem(
                  icon: Icons.palette_rounded,
                  title: 'Appearance',
                  subtitle: 'Dark',
                  onTap: () => _showAppearanceSheet(context),
                ),
                _MenuItem(
                  icon: Icons.download_rounded,
                  title: 'Downloads',
                  subtitle: null,
                  onTap: () => _showInfoSheet(context, 'Downloads', 'Downloaded songs and setlists will appear here for offline use.'),
                ),
                _MenuItem(
                  icon: Icons.wifi_off_rounded,
                  title: 'Offline Songs',
                  subtitle: null,
                  onTap: () => _showInfoSheet(context, 'Offline Songs', 'Songs saved for offline access during rehearsals and performances.'),
                ),
                _MenuItem(
                  icon: Icons.notifications_none_rounded,
                  title: 'Notifications',
                  subtitle: null,
                  onTap: () => _showNotificationsSheet(context),
                ),
                _MenuItem(
                  icon: Icons.storage_rounded,
                  title: 'Storage',
                  subtitle: null,
                  onTap: () => _showStorageInfo(context),
                ),
                _MenuItem(
                  icon: Icons.devices_rounded,
                  title: 'Connected Devices',
                  subtitle: null,
                  onTap: () => _showInfoSheet(context, 'Connected Devices', 'Manage connections to other devices for live sync and collaboration.'),
                ),
                _MenuItem(
                  icon: Icons.info_outline_rounded,
                  title: 'About',
                  subtitle: null,
                  onTap: () => _showAboutSheet(context),
                  isLast: true,
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),
          Text(
            'Version 1.0.0',
            style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary),
          ),
          const SizedBox(height: 4),
          Text(
            'Made for Worship',
            style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary.withValues(alpha: 0.5)),
          ),
          const SizedBox(height: AppSpacing.xl),

          if (!hasInfo)
            TapSpring(
              onTap: () => setState(() => _editing = true),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  gradient: AppColors.gradientAccent,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Center(
                  child: Text('Create Profile',
                      style: AppTypography.labelLarge.copyWith(color: const Color(0xFF1A1200), fontWeight: FontWeight.w600)),
                ),
              ),
            ),

          const SizedBox(height: AppSpacing.lg),
          if (hasInfo)
            TapSpring(
              onTap: () => setState(() => _editing = true),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Center(
                  child: Text('Edit Profile',
                      style: AppTypography.labelLarge.copyWith(color: AppColors.textSecondary)),
                ),
              ),
            ),

          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }

  void _showAppearanceSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(width: 32, height: 4, decoration: BoxDecoration(color: AppColors.surfaceHighest, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 12),
            Text('Appearance', style: AppTypography.titleMedium.copyWith(color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            ListTile(
              leading: Container(
                width: 32, height: 32,
                decoration: BoxDecoration(color: AppColors.surfaceHigh, borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.dark_mode_rounded, color: AppColors.accent, size: 18),
              ),
              title: Text('Dark Mode', style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary)),
              subtitle: Text('Always on', style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary)),
              trailing: Container(
                width: 20, height: 20,
                decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.check_rounded, color: AppColors.background, size: 14),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showNotificationsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(width: 32, height: 4, decoration: BoxDecoration(color: AppColors.surfaceHighest, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 12),
            Text('Notifications', style: AppTypography.titleMedium.copyWith(color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            SwitchListTile(
              secondary: const Icon(Icons.music_note, color: AppColors.accent, size: 20),
              title: Text('Service Reminders', style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary)),
              subtitle: Text('Before each service', style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary)),
              value: true,
              onChanged: (_) {},
              activeColor: AppColors.accent,
            ),
            SwitchListTile(
              secondary: const Icon(Icons.people_rounded, color: AppColors.textSecondary, size: 20),
              title: Text('Band Updates', style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary)),
              subtitle: Text('When setlists change', style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary)),
              value: false,
              onChanged: (_) {},
              activeColor: AppColors.accent,
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showStorageInfo(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(width: 32, height: 4, decoration: BoxDecoration(color: AppColors.surfaceHighest, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 12),
            Text('Storage', style: AppTypography.titleMedium.copyWith(color: AppColors.textPrimary)),
            const SizedBox(height: 16),
            _storageRow('Songs', '0 KB'),
            _storageRow('Backing Tracks', '0 KB'),
            _storageRow('Cache', '0 KB'),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: TapSpring(
                onTap: () => Navigator.pop(ctx),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.errorMuted,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Center(
                    child: Text('Clear Cache', style: AppTypography.labelLarge.copyWith(color: AppColors.error)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _storageRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 6),
      child: Row(
        children: [
          Text(label, style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
          const Spacer(),
          Text(value, style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  void _showAboutSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(width: 32, height: 4, decoration: BoxDecoration(color: AppColors.surfaceHighest, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            Container(
              width: 56, height: 56,
              decoration: BoxDecoration(
                color: AppColors.surfaceHigh,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: const Icon(Icons.music_note_rounded, color: AppColors.accent, size: 28),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Worship Ready', style: AppTypography.titleLarge.copyWith(color: AppColors.textPrimary)),
            const SizedBox(height: 4),
            Text('Version 1.0.0', style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary)),
            const SizedBox(height: AppSpacing.md),
            _storageRow('Platform', 'Flutter'),
            _storageRow('Database', 'Drift/SQLite'),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }

  Widget _buildEditView(ProfileData profile) {
    final notifier = ref.read(profileProvider.notifier);
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          decoration: const BoxDecoration(
            color: AppColors.background,
            border: Border(bottom: BorderSide(color: AppColors.divider, width: 0.5)),
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.close_rounded, size: 22, color: AppColors.textSecondary),
                onPressed: () => setState(() => _editing = false),
              ),
              const Spacer(),
              Text('Edit Profile', style: AppTypography.titleMedium.copyWith(color: AppColors.textPrimary)),
              const Spacer(),
              GestureDetector(
                onTap: () => setState(() => _editing = false),
                child: Text('Done', style: AppTypography.labelLarge.copyWith(color: AppColors.accent)),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _editField('Full Name', profile.name, 'Your name', notifier.updateName),
                const SizedBox(height: AppSpacing.md),
                _editField('Church / Band', profile.church, 'Your church or band', notifier.updateChurch),
                const SizedBox(height: AppSpacing.md),
                _editField('Years Playing', profile.yearsPlaying, 'e.g. 5', notifier.updateYearsPlaying),
                const SizedBox(height: AppSpacing.lg),
                _sectionLabel('ROLES'),
                const SizedBox(height: AppSpacing.sm),
                _buildChips(ProfileData.allRoles, profile.roles, (role) => notifier.toggleRole(role)),
                const SizedBox(height: AppSpacing.lg),
                _sectionLabel('INSTRUMENTS'),
                const SizedBox(height: AppSpacing.sm),
                _buildInstrumentRow(profile, notifier),
                const SizedBox(height: AppSpacing.lg),
                _sectionLabel('VOCAL RANGE'),
                const SizedBox(height: AppSpacing.sm),
                _buildChips(
                  ProfileData.allVocalRanges,
                  profile.vocalRange.isNotEmpty ? [profile.vocalRange] : [],
                  (range) => notifier.updateVocalRange(range),
                  singleSelect: true,
                ),
                const SizedBox(height: AppSpacing.lg),
                _sectionLabel('EXPERIENCE LEVEL'),
                const SizedBox(height: AppSpacing.sm),
                _buildChips(
                  ProfileData.allExperienceLevels,
                  profile.experienceLevel.isNotEmpty ? [profile.experienceLevel] : [],
                  (level) => notifier.updateExperienceLevel(level),
                  singleSelect: true,
                ),
                const SizedBox(height: AppSpacing.lg),
                _sectionLabel('GENRES'),
                const SizedBox(height: AppSpacing.sm),
                _buildChips(ProfileData.allGenres, profile.genres, (genre) => notifier.toggleGenre(genre.trim())),
                const SizedBox(height: AppSpacing.lg),
                _sectionLabel('BIO'),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: TextFormField(
                    initialValue: profile.bio,
                    maxLines: 4,
                    style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Tell us about yourself...',
                      hintStyle: AppTypography.bodyMedium.copyWith(color: AppColors.textTertiary),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.all(AppSpacing.md),
                    ),
                    onChanged: (v) => notifier.updateBio(v),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _editField(String label, String value, String hint, Function(String) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.labelMedium.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: AppSpacing.xs),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: TextFormField(
            initialValue: value,
            style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTypography.bodyMedium.copyWith(color: AppColors.textTertiary),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 12),
            ),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildInstrumentRow(ProfileData profile, dynamic notifier) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: ProfileData.allInstruments.map((inst) {
        final active = profile.instruments.contains(inst);
        return GestureDetector(
          onTap: () => notifier.toggleInstrument(inst),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: active ? AppColors.accentMuted : AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(
                color: active ? AppColors.accent.withValues(alpha: 0.3) : AppColors.outline,
                width: 0.5,
              ),
            ),
            child: Text(
              inst[0].toUpperCase() + inst.substring(1),
              style: AppTypography.labelMedium.copyWith(
                color: active ? AppColors.accent : AppColors.textSecondary,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildChips(List<String> options, List<String> selected, Function(String) onTap, {bool singleSelect = false}) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: options.map((option) {
        final active = selected.contains(option);
        return GestureDetector(
          onTap: () => onTap(option),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: active ? AppColors.accentMuted : AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(
                color: active ? AppColors.accent.withValues(alpha: 0.3) : AppColors.outline,
                width: 0.5,
              ),
            ),
            child: Text(
              option,
              style: AppTypography.labelMedium.copyWith(
                color: active ? AppColors.accent : AppColors.textSecondary,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _sectionLabel(String label) {
    return Text(
      label,
      style: AppTypography.labelSmall.copyWith(color: AppColors.textTertiary, letterSpacing: 0.8),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;

  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Column(
          children: [
            Text(value, style: AppTypography.headlineMedium.copyWith(color: AppColors.textPrimary)),
            const SizedBox(height: 4),
            Text(label, style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary)),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final Widget child;

  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: child,
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool isLast;

  const _MenuItem({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return TapSpring(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 13),
        decoration: isLast
            ? null
            : const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.divider, width: 0.5)),
              ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.textSecondary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(title, style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary)),
            ),
            if (subtitle != null)
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: Text(subtitle!, style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary)),
              ),
            Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}

void _showInfoSheet(BuildContext context, String title, String description) {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(width: 32, height: 4, decoration: BoxDecoration(color: AppColors.surfaceHighest, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 12),
          Text(title, style: AppTypography.titleMedium.copyWith(color: AppColors.textPrimary)),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Text(description, textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(color: AppColors.textTertiary, height: 1.5)),
          ),
          const SizedBox(height: 24),
        ],
      ),
    ),
  );
}

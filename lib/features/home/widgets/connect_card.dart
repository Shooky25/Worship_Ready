import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens/app_spacing.dart';
import '../../../core/theme/tokens/app_radius.dart';
import '../../../core/theme/tokens/app_typography.dart';
import '../../../core/widgets/app_card.dart';

class ConnectHomeCard extends StatelessWidget {
  final bool isConnected;
  final bool isHost;
  final int memberCount;
  final VoidCallback onHost;
  final VoidCallback onJoin;
  final VoidCallback? onDisconnect;

  const ConnectHomeCard({
    super.key,
    required this.isConnected,
    required this.isHost,
    required this.memberCount,
    required this.onHost,
    required this.onJoin,
    this.onDisconnect,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: isConnected ? _buildConnected() : _buildDisconnected(),
    );
  }

  Widget _buildConnected() {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const Icon(Icons.wifi_rounded, color: AppColors.success, size: 22),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isHost ? 'Leading Session' : 'Connected',
                  style: AppTypography.titleMedium.copyWith(color: AppColors.success),
                ),
                const SizedBox(height: 2),
                Text(
                  '${isHost ? 'Host' : 'Member'} · $memberCount device${memberCount == 1 ? '' : 's'}',
                  style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary),
                ),
              ],
            ),
          ),
          if (onDisconnect != null)
            TextButton(
              onPressed: onDisconnect,
              child: Text('Disconnect', style: TextStyle(color: AppColors.error, fontSize: 12)),
            ),
        ],
      ),
    );
  }

  Widget _buildDisconnected() {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: AppColors.textTertiary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Text('Band Connection', style: AppTypography.titleMedium),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Connect your band on the same WiFi — no internet needed.',
            style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: onHost,
                  icon: const Icon(Icons.wifi_tethering_rounded, size: 18),
                  label: const Text('Host'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onJoin,
                  icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                  label: const Text('Scan & Join'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

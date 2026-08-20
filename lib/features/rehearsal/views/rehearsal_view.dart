import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../sync/providers/sync_provider.dart';

class RehearsalView extends ConsumerWidget {
  const RehearsalView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncState = ref.watch(syncProvider);
    final notifier = ref.read(syncProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rehearsal'),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Chip(
              label: Text(
                syncState.role.name.toUpperCase(),
                style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
              ),
              backgroundColor: syncState.role == BandRole.leader
                  ? Colors.green
                  : (syncState.role == BandRole.disconnected ? Colors.grey : Colors.orange),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Tempo: ${syncState.currentBpm} BPM',
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 16)),
                Text('Time Signature: ${syncState.timeSignature}',
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 16)),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: Text(
                'Active line: ${syncState.activeLineIndex}',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 16),
              ),
            ),
          ),
          _buildTransportControlPanel(syncState, notifier),
        ],
      ),
    );
  }

  Widget _buildTransportControlPanel(SyncState state, SyncNotifier notifier) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      color: AppColors.surface,
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              iconSize: 48.0,
              icon: Icon(state.isPlaying
                  ? Icons.pause_circle_filled
                  : Icons.play_circle_filled),
              color: AppColors.accent,
              onPressed: () => notifier.togglePlayback(),
            ),
          ],
        ),
      ),
    );
  }
}

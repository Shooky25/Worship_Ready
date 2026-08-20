import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' show Value;
import '../../../core/database/app_database.dart';
import '../../../core/network/band_connect_service.dart';
import '../../../core/providers/providers.dart';
import '../../../core/services/pedal_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../sync/providers/sync_provider.dart';
import '../widgets/host_session_sheet.dart';
import '../widgets/scan_join_sheet.dart';

class ConnectTab extends ConsumerStatefulWidget {
  const ConnectTab({super.key});

  @override
  ConsumerState<ConnectTab> createState() => _ConnectTabState();
}

class _ConnectTabState extends ConsumerState<ConnectTab> {
  PedalService? _pedalService;
  bool _pedalEnabled = false;

  @override
  void initState() {
    super.initState();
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
              Text(artist, style: const TextStyle(color: AppColors.textTertiary)),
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

    // Remove the specific song that was shown (by matching data), not just the last
    final pending = [...ref.read(pendingSongSharesProvider.notifier).state];
    pending.removeWhere((p) => identical(p, songData));
    ref.read(pendingSongSharesProvider.notifier).state = pending;
  }

  void _togglePedal(bool enabled) {
    setState(() {
      _pedalEnabled = enabled;
    });
    if (enabled) {
      _pedalService?.dispose();
      _pedalService = PedalService(
        onAction: (action) {
          if (!mounted) return;
          switch (action) {
            case PedalAction.nextSection:
              ref.read(syncProvider.notifier).jumpToSection(
                ref.read(syncProvider).activeSectionIndex + 1,
              );
            case PedalAction.prevSection:
              ref.read(syncProvider.notifier).jumpToSection(
                (ref.read(syncProvider).activeSectionIndex - 1)
                    .clamp(0, ref.read(syncProvider).sections.length - 1),
              );
            case PedalAction.togglePlayback:
              ref.read(syncProvider.notifier).togglePlayback();
            case PedalAction.nextSong:
              ref.read(syncProvider.notifier).nextSong();
            case PedalAction.prevSong:
              ref.read(syncProvider.notifier).prevSong();
          }
        },
      );
      _pedalService!.start();
    } else {
      _pedalService?.dispose();
      _pedalService = null;
    }
  }

  @override
  void dispose() {
    _pedalService?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(pendingSongSharesProvider, (prev, next) {
      if (next.isEmpty) return;
      final pending = next.last;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showShareAcceptDialog(pending);
      });
    });
    final netState = ref.watch(connectionStateProvider);
    final memberCount = ref.watch(connectedMembersCountProvider);
    final service = ref.watch(connectionServiceProvider);

    if (netState == NetConnectionState.connected) {
      return _buildConnectedView(context, ref, service, memberCount);
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              const Text(
                "Connect your whole band on the same WiFi — no internet, no accounts, no IP typing needed.",
                style: TextStyle(fontSize: 15, color: AppColors.textTertiary, height: 1.4),
              ),
              const SizedBox(height: 28),
              _buildActionCard(
                icon: Icons.sensors,
                iconColor: const Color(0xFFFF9F0A),
                title: "Host a session",
                subtitle: "Your phone controls the chart. Show the QR — everyone scans to join.",
                onTap: () { HapticHelper.medium(); _showHostSheet(context); },
              ),
              const SizedBox(height: 16),
              _buildActionCard(
                icon: Icons.qr_code_scanner,
                iconColor: AppColors.accent,
                title: "Scan & join",
                subtitle: "Point your camera at the host's QR code. Connects automatically.",
                onTap: () { HapticHelper.medium(); _showScanSheet(context); },
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: AppColors.textTertiary, size: 20),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "Everyone must be on the same WiFi or phone hotspot. No internet needed.",
                        style: TextStyle(color: AppColors.textTertiary, fontSize: 13, height: 1.3),
                      ),
                    ),
                  ],
                ),
              ),
              if (netState == NetConnectionState.error)
                Container(
                  margin: const EdgeInsets.only(top: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.error, color: Colors.red, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              service.errorMessage ?? 'Connection error',
                              style: const TextStyle(color: Colors.red, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Make sure both devices are on the same WiFi network. '
                        'If using a hotspot, check that the host device has cellular/mobile data off.',
                        style: TextStyle(color: Colors.red.shade200, fontSize: 12, height: 1.3),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              _buildPedalSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard({required IconData icon, required Color iconColor, required String title, required String subtitle, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(fontSize: 13, color: AppColors.textTertiary, height: 1.3)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectedView(BuildContext context, WidgetRef ref, BandConnectService service, int memberCount) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.wifi, color: AppColors.textPrimary, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            service.isHost ? 'Leading session' : 'Connected',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          Text(
                            '${service.isHost ? 'Host' : 'Member'} • $memberCount member${memberCount == 1 ? '' : 's'}',
                            style: const TextStyle(color: AppColors.textTertiary, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text('CONNECTED DEVICES',
                  style: TextStyle(color: AppColors.textTertiary, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              const SizedBox(height: 12),
              Expanded(
                child: ListView(
                  children: [
                    _buildDeviceTile(service.sessionId ?? 'Session', service.isHost ? 'Host' : 'You', true),
                    ...service.connectedMembers.map((m) => _buildDeviceTile(m.id, 'Member', false)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    service.disconnect();
                  },
                  icon: const Icon(Icons.link_off, color: Colors.red),
                  label: const Text('Disconnect', style: TextStyle(color: Colors.red)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildPedalSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDeviceTile(String id, String label, bool isSelf) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isSelf ? const Color(0xFFFF9F0A).withValues(alpha: 0.15) : AppColors.textTertiary.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isSelf ? Icons.person : Icons.phonelink,
              color: isSelf ? const Color(0xFFFF9F0A) : AppColors.textTertiary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text(id.length > 16 ? '${id.substring(0, 16)}...' : id,
                    style: const TextStyle(color: AppColors.textTertiary, fontSize: 11)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text('Connected', style: TextStyle(color: Colors.green, fontSize: 11)),
          ),
        ],
      ),
    );
  }

  Widget _buildPedalSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _pedalEnabled
                  ? Colors.green.withValues(alpha: 0.15)
                  : AppColors.textTertiary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.pedal_bike,
              color: _pedalEnabled ? Colors.green : AppColors.textTertiary,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Foot Pedal Support',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary)),
                const SizedBox(height: 2),
                Text(
                  _pedalEnabled
                      ? 'Listening — page up/down for sections, space to play/pause'
                      : 'Bluetooth page-turner & keyboard support',
                  style: const TextStyle(color: AppColors.textTertiary, fontSize: 12),
                ),
              ],
            ),
          ),
          Switch(
            value: _pedalEnabled,
            onChanged: _togglePedal,
            activeThumbColor: Colors.green,
          ),
        ],
      ),
    );
  }

  void _showHostSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const HostSessionSheet(),
    );
  }

  void _showScanSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const ScanJoinSheet(),
    );
  }
}

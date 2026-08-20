import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:worship_ready/core/providers/connection_providers.dart';
import '../services/live_connection_service.dart';

final liveConnectionProvider = Provider<LiveConnectionService>((ref) {
  final bandService = ref.read(connectionServiceProvider);
  final svc = LiveConnectionService(bandService: bandService);
  ref.onDispose(() => svc.dispose());
  return svc;
});

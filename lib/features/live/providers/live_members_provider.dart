import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/live_member.dart';

final liveMembersProvider = StateNotifierProvider<LiveMembersNotifier, List<LiveMember>>((ref) {
  return LiveMembersNotifier();
});

class LiveMembersNotifier extends StateNotifier<List<LiveMember>> {
  LiveMembersNotifier() : super([]);

  void addMember(LiveMember member) {
    state = [...state, member];
  }

  void removeMember(String deviceId) {
    state = state.where((m) => m.deviceId != deviceId).toList();
  }

  void updateConnectionStatus(String deviceId, bool isConnected) {
    state = state.map((m) {
      if (m.deviceId == deviceId) return m.copyWith(isConnected: isConnected);
      return m;
    }).toList();
  }

  void clear() {
    state = [];
  }
}

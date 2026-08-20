import '../models/live_session_state.dart';
import '../models/live_member.dart';

class LiveSessionRecovery {
  LiveSessionState? _lastKnownState;
  List<LiveMember> _lastKnownMembers = [];

  void saveState(LiveSessionState state) {
    _lastKnownState = state;
  }

  void saveMembers(List<LiveMember> members) {
    _lastKnownMembers = List.from(members);
  }

  LiveSessionState? get lastKnownState => _lastKnownState;
  List<LiveMember> get lastKnownMembers => _lastKnownMembers;

  void clear() {
    _lastKnownState = null;
    _lastKnownMembers = [];
  }
}

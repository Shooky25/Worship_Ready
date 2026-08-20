enum LiveRole {
  host,
  tech,
  worshipLeader,
  musician,
  observer,
}

extension LiveRoleX on LiveRole {
  bool get canControlSection => this == LiveRole.host || this == LiveRole.tech || this == LiveRole.worshipLeader;
  bool get canNavigateSong => this == LiveRole.host || this == LiveRole.tech;
  bool get canManageMembers => this == LiveRole.host || this == LiveRole.tech;
  bool get canEndSession => this == LiveRole.host;
  bool get canLockSession => this == LiveRole.host || this == LiveRole.tech;
}

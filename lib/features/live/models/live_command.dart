enum LiveCommand {
  nextSection,
  previousSection,
  jumpToSection,
  nextSong,
  previousSong,
  restartSong,
  repeatSection,
  lockSession,
  unlockSession,
  endSession,
  syncRequest,

  // client -> server
  hello,
  joinSession,
  leaveSession,
}

extension LiveCommandX on LiveCommand {
  String get wireName {
    switch (this) {
      case LiveCommand.nextSection: return 'NEXT_SECTION';
      case LiveCommand.previousSection: return 'PREVIOUS_SECTION';
      case LiveCommand.jumpToSection: return 'JUMP_TO_SECTION';
      case LiveCommand.nextSong: return 'NEXT_SONG';
      case LiveCommand.previousSong: return 'PREVIOUS_SONG';
      case LiveCommand.restartSong: return 'RESTART_SONG';
      case LiveCommand.repeatSection: return 'REPEAT_SECTION';
      case LiveCommand.lockSession: return 'LOCK_SESSION';
      case LiveCommand.unlockSession: return 'UNLOCK_SESSION';
      case LiveCommand.endSession: return 'END_SESSION';
      case LiveCommand.syncRequest: return 'SYNC_REQUEST';
      case LiveCommand.hello: return 'HELLO';
      case LiveCommand.joinSession: return 'JOIN_SESSION';
      case LiveCommand.leaveSession: return 'LEAVE_SESSION';
    }
  }

  static LiveCommand? fromWire(String name) {
    return LiveCommand.values.where((c) => c.wireName == name).firstOrNull;
  }
}

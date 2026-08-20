class UndoHistory<T> {
  final int maxSteps;
  final List<T> _past = [];
  final List<T> _future = [];

  UndoHistory({this.maxSteps = 50});

  bool get canUndo => _past.isNotEmpty;
  bool get canRedo => _future.isNotEmpty;

  void push(T state) {
    _past.add(state);
    if (_past.length > maxSteps) _past.removeAt(0);
    _future.clear();
  }

  T? undo(T current) {
    if (!canUndo) return null;
    _future.add(current);
    return _past.removeLast();
  }

  T? redo(T current) {
    if (!canRedo) return null;
    _past.add(current);
    return _future.removeLast();
  }

  void clear() {
    _past.clear();
    _future.clear();
  }
}

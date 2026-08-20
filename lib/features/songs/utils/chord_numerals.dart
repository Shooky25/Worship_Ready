const _notes = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'];
const _flatToSharp = {
  'Db': 'C#', 'Eb': 'D#', 'Gb': 'F#', 'Ab': 'G#', 'Bb': 'A#', 'Cb': 'B', 'Fb': 'E',
};

const _majorNumerals = ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII'];
const _minorNumerals = ['i', 'ii', 'iii', 'iv', 'v', 'vi', 'vii'];

const _majorIntervalMap = {0: 0, 2: 1, 4: 2, 5: 3, 7: 4, 9: 5, 11: 6};
const _minorIntervalMap = {0: 0, 2: 1, 3: 2, 5: 3, 7: 4, 8: 5, 10: 6};

String _normalize(String note) {
  return _flatToSharp[note] ?? note;
}

bool _isMinorKey(String key) {
  final m = RegExp(r'^[A-G][#b]?m$').firstMatch(key);
  return m != null;
}

String _extractRoot(String chord) {
  final m = RegExp(r'^([A-G][#b]?)(.*)$').firstMatch(chord);
  return m?.group(1) ?? '';
}

String _extractSuffix(String chord) {
  final m = RegExp(r'^([A-G][#b]?)(.*)$').firstMatch(chord);
  return m?.group(2) ?? '';
}

String _qualityLabel(String suffix) {
  if (suffix.isEmpty || suffix == 'M' || suffix == 'maj') return '';
  if (suffix == 'm' || suffix == 'min') return 'm';
  if (suffix == 'dim' || suffix == '°' || suffix == 'o') return '°';
  if (suffix == 'aug' || suffix == '+' || suffix == '+5') return '+';
  if (suffix.startsWith('m') && !suffix.startsWith('maj')) {
    return 'm${suffix.substring(1)}';
  }
  return suffix;
}

bool _isMinorQuality(String suffix) {
  if (suffix == 'aug' || suffix == '+' || suffix == '+5') return false;
  if (suffix.startsWith('maj')) return false;
  return suffix.startsWith('m') || suffix == 'min' || suffix == 'dim' || suffix == '°' || suffix == 'o';
}

String chordToNumeral(String chord, String key) {
  if (chord.isEmpty || key.isEmpty) return chord;

  final root = _normalize(_extractRoot(chord));
  final suffix = _extractSuffix(chord);
  final isMin = _isMinorKey(key);
  final keyRoot = _normalize(_extractRoot(key));

  final rootIdx = _notes.indexOf(root);
  final keyIdx = _notes.indexOf(keyRoot);
  if (rootIdx == -1 || keyIdx == -1) return chord;

  final interval = (rootIdx - keyIdx + 12) % 12;
  final intervalMap = isMin ? _minorIntervalMap : _majorIntervalMap;
  final degree = intervalMap[interval];

  if (degree == null) {
    final numerals = isMin ? _minorNumerals : _majorNumerals;
    final nearest = _findNearestDegree(interval, intervalMap);
    if (nearest == -1) return chord;
    String n = numerals[nearest];
    if (interval > nearest * 2) {
      n = '$n#';
    } else {
      n = '${n}b';
    }
    final ql = _qualityLabel(suffix);
    return ql.isEmpty ? n : '$n$ql';
  }

  final isChordMinor = _isMinorQuality(suffix);
  final numerals = isMin ? _minorNumerals : _majorNumerals;

  String numeral;
  if (isChordMinor) {
    numeral = numerals[degree].toLowerCase();
  } else {
    numeral = numerals[degree].toUpperCase();
  }

  final ql = _qualityLabel(suffix);
  // Skip plain 'm' suffix when already lowercase (minor implied)
  // Strip leading 'm' from extensions like 'm7' → '7' when minor is implied
  String suffixToAdd = ql;
  if (isChordMinor) {
    if (ql == 'm' || ql == 'min') {
      suffixToAdd = '';
    } else if (ql.startsWith('m')) {
      suffixToAdd = ql.substring(1);
    }
  }
  if (suffixToAdd.isNotEmpty) {
    numeral = '$numeral$suffixToAdd';
  }

  return numeral;
}

int _findNearestDegree(int interval, Map<int, int> map) {
  int best = -1;
  int bestDist = 100;
  for (final entry in map.entries) {
    final dist = (interval - entry.key).abs();
    if (dist < bestDist) {
      bestDist = dist;
      best = entry.value;
    }
  }
  return best;
}

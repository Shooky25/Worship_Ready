import '../models/song_models.dart';

class ChordProResult {
  final String title;
  final String artist;
  final String? key;
  final List<SectionData> sections;

  const ChordProResult({
    this.title = '',
    this.artist = '',
    this.key,
    this.sections = const [],
  });
}

ChordProResult parseChordPro(String input) {
  final lines = input.split('\n');
  String title = '';
  String artist = '';
  String? key;
  String currentSection = '';
  final sections = <SectionData>[];
  var sectionId = 0;

  for (final raw in lines) {
    final line = raw.trimRight();
    if (line.isEmpty) continue;

    if (line.startsWith('{title:') || line.startsWith('{t:')) {
      title = _extractTag(line);
    } else if (line.startsWith('{artist:') || line.startsWith('{a:')) {
      artist = _extractTag(line);
    } else if (line.startsWith('{key:') || line.startsWith('{k:')) {
      key = _extractTag(line);
    } else if (line.startsWith('{start_of_chorus}') || line == '{soc}') {
      currentSection = 'Chorus';
      _ensureSection(sections, sectionId++, 'Chorus');
    } else if (line.startsWith('{end_of_chorus}') || line == '{eoc}') {
      currentSection = '';
    } else if (line.startsWith('{start_of_verse}') || line == '{sov}') {
      final tag = _parseTagValue(line, 'start_of_verse', 'sov');
      currentSection = tag.isNotEmpty ? 'Verse $tag' : 'Verse';
      _ensureSection(sections, sectionId++, currentSection);
    } else if (line.startsWith('{c:') || line.startsWith('{comment:')) {
      // comment - add as lyrics line
      final comment = _extractTag(line);
      if (sections.isEmpty) _ensureSection(sections, sectionId++, '');
      sections.last.lines.add(LineData(
        id: 'l${DateTime.now().microsecondsSinceEpoch}',
        lyrics: comment,
      ));
    } else if (line.startsWith('{') && line.endsWith('}')) {
      // unknown directive - skip
      continue;
    } else {
      // Regular line - detect if it's a chord line or lyric line
      if (_isChordLine(line)) {
        if (sections.isEmpty) _ensureSection(sections, sectionId++, '');
        final chords = _parseChordsFromLine(line);
        sections.last.lines.add(LineData(
          id: 'l${DateTime.now().microsecondsSinceEpoch}',
          chords: chords,
          lyrics: '',
          isChordLine: true,
        ));
      } else {
        if (sections.isEmpty) _ensureSection(sections, sectionId++, '');
        // Check if previous line was a chord line - if so, add lyrics to that line
        if (sections.last.lines.isNotEmpty &&
            sections.last.lines.last.isChordLine &&
            sections.last.lines.last.lyrics.isEmpty) {
          final lastIdx = sections.last.lines.length - 1;
          sections.last.lines[lastIdx] = LineData(
            id: sections.last.lines[lastIdx].id,
            chords: sections.last.lines[lastIdx].chords,
            lyrics: line,
            isChordLine: true,
          );
        } else {
          sections.last.lines.add(LineData(
            id: 'l${DateTime.now().microsecondsSinceEpoch}',
            lyrics: line,
          ));
        }
      }
    }
  }

  if (sections.isEmpty) {
    sections.add(SectionData(id: 's0', name: ''));
  }

  return ChordProResult(
    title: title,
    artist: artist,
    key: key,
    sections: sections,
  );
}

String _extractTag(String line) {
  final colonIdx = line.indexOf(':');
  if (colonIdx == -1) return '';
  var value = line.substring(colonIdx + 1).trim();
  if (value.endsWith('}')) value = value.substring(0, value.length - 1);
  return value.trim();
}

String _parseTagValue(String line, String longTag, String shortTag) {
  var remaining = line.substring(1); // remove {
  if (remaining.startsWith('$longTag:')) {
    return remaining.substring(longTag.length + 1).replaceFirst('}', '');
  }
  if (remaining.startsWith('$shortTag:')) {
    return remaining.substring(shortTag.length + 1).replaceFirst('}', '');
  }
  return '';
}

void _ensureSection(List<SectionData> sections, int id, String name) {
  final existing = sections.where((s) => s.name == name).lastOrNull;
  if (existing == null) {
    sections.add(SectionData(id: 's$id', name: name));
  }
}

bool _isChordLine(String line) {
  if (line.trim().isEmpty) return false;
  // A chord line consists of chord names separated by spaces
  // Each chord starts with A-G, optionally followed by #/b and suffixes
  final parts = line.trim().split(RegExp(r'\s+'));
  if (parts.isEmpty) return false;
  final chordPattern = RegExp(r'^[A-G][#b]?(m|M|dim|aug|sus|add|[0-9])*[0-9]*$');
  final chordCount = parts.where((p) => chordPattern.hasMatch(p)).length;
  // If 60%+ of parts look like chords, it's a chord line
  return chordCount >= (parts.length * 0.6) && chordCount >= 1;
}

List<String> _parseChordsFromLine(String line) {
  return line.trim().split(RegExp(r'\s+'));
}

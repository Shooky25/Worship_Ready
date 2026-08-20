import '../models/song_models.dart';

final _sectionHeaderRegex = RegExp(r'^\[(.+)\]$|^\{section:\s*(.+)\}$');

ParseResult parseTextSong(String text) {
  final rawLines = text.split('\n');
  final sections = <SectionData>[];
  SectionData? currentSection;
  final pairedLines = <String>[];

  for (final rawLine in rawLines) {
    final trimmed = rawLine.trim();
    if (trimmed.isEmpty) continue;

    final headerMatch = _sectionHeaderRegex.firstMatch(trimmed);
    if (headerMatch != null) {
      _flushSingle(pairedLines, currentSection);
      final name = (headerMatch.group(1) ?? headerMatch.group(2) ?? '').trim();
      currentSection = SectionData(id: _uuid(), name: name.isNotEmpty ? name : 'Verse 1', lines: []);
      sections.add(currentSection);
      continue;
    }

    if (currentSection == null) {
      currentSection = SectionData(id: _uuid(), name: 'Verse 1', lines: []);
      sections.add(currentSection);
    }

    pairedLines.add(trimmed);
    // Strict pair: line 1 = lyrics, line 2 = chords (always)
    if (pairedLines.length == 2) {
      currentSection.lines.add(LineData(
        id: _uuid(),
        lyrics: pairedLines[0],
        chords: pairedLines[1].split(RegExp(r'\s+')),
        isChordLine: true,
      ));
      pairedLines.clear();
    }
  }

  _flushSingle(pairedLines, currentSection);

  if (sections.isEmpty) {
    sections.add(SectionData(id: _uuid(), name: 'Section 1'));
  }
  for (final section in sections) {
    if (section.lines.isEmpty) {
      section.lines.add(LineData(id: _uuid(), lyrics: ''));
    }
  }
  return ParseResult(sections: sections, rawText: text);
}

void _flushSingle(List<String> pairedLines, SectionData? currentSection) {
  if (pairedLines.isEmpty || currentSection == null) return;
  currentSection.lines.add(LineData(
    id: _uuid(),
    lyrics: pairedLines[0],
    chords: [],
    isChordLine: false,
  ));
  pairedLines.clear();
}

class ParseResult {
  final List<SectionData> sections;
  final String rawText;

  const ParseResult({required this.sections, required this.rawText});
}

String _uuid() {
  return DateTime.now().microsecondsSinceEpoch.toRadixString(36) +
      _chars.substring(0, 4);
}

const String _chars = 'abcdefghijklmnopqrstuvwxyz0123456789';

String generateId() => _uuid();

String sectionsToText(List<SectionData> sections) {
  final buf = StringBuffer();
  for (final section in sections) {
    if (section.name.isNotEmpty) {
      buf.writeln('[${section.name}]');
    }
    var i = 0;
    while (i < section.lines.length) {
      final line = section.lines[i];
      // Backward compat: chord-only line followed by a lyrics-only line → merge as pair
      if (line.lyrics.isEmpty && line.chords.isNotEmpty && i + 1 < section.lines.length) {
        final next = section.lines[i + 1];
        if (next.lyrics.isNotEmpty) {
          buf.writeln(next.lyrics);
          buf.writeln(line.chords.join('  '));
          i += 2;
          continue;
        }
      }
      buf.writeln(line.lyrics);
      if (line.chords.isNotEmpty) {
        buf.writeln(line.chords.join('  '));
      } else {
        buf.writeln();
      }
      i++;
    }
    buf.writeln();
  }
  return buf.toString().trimRight();
}

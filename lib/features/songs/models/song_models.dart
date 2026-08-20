import 'dart:convert';

class SectionData {
  final String id;
  String name;
  List<LineData> lines;

  SectionData({
    required this.id,
    this.name = '',
    List<LineData>? lines,
  }) : lines = lines ?? [LineData.empty()];

  factory SectionData.empty() => SectionData(
    id: _uuid(),
    name: '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'lines': lines.map((l) => l.toJson()).toList(),
  };

  factory SectionData.fromJson(Map<String, dynamic> json) => SectionData(
    id: json['id'] as String,
    name: json['name'] as String? ?? '',
    lines: (json['lines'] as List<dynamic>?)
        ?.map((l) => LineData.fromJson(l as Map<String, dynamic>))
        .toList() ?? [],
  );
}

class LineData {
  final String id;
  String lyrics;
  List<String> chords;
  bool isChordLine;

  LineData({
    required this.id,
    this.lyrics = '',
    List<String>? chords,
    this.isChordLine = false,
  }) : chords = chords ?? [];

  factory LineData.empty() => LineData(id: _uuid());

  Map<String, dynamic> toJson() => {
    'id': id,
    'lyrics': lyrics,
    'chords': chords,
    'isChordLine': isChordLine,
  };

  factory LineData.fromJson(Map<String, dynamic> json) => LineData(
    id: json['id'] as String,
    lyrics: json['lyrics'] as String? ?? '',
    chords: (json['chords'] as List<dynamic>?)
        ?.map((c) => c as String)
        .toList() ?? [],
    isChordLine: json['isChordLine'] as bool? ?? false,
  );
}

class SectionTimestamp {
  final String sectionId;
  double timestamp;

  SectionTimestamp({required this.sectionId, required this.timestamp});

  Map<String, dynamic> toJson() => {
    'sectionId': sectionId,
    'timestamp': timestamp,
  };

  factory SectionTimestamp.fromJson(Map<String, dynamic> json) =>
      SectionTimestamp(
        sectionId: json['sectionId'] as String,
        timestamp: (json['timestamp'] as num).toDouble(),
      );
}

List<SectionTimestamp> parseSectionTimestamps(String? json) {
  if (json == null || json.isEmpty) return [];
  try {
    final list = jsonDecode(json) as List<dynamic>;
    return list
        .map((e) => SectionTimestamp.fromJson(e as Map<String, dynamic>))
        .toList();
  } catch (_) {
    return [];
  }
}

String encodeSectionTimestamps(List<SectionTimestamp> timestamps) {
  return jsonEncode(timestamps.map((t) => t.toJson()).toList());
}

List<SectionData> parseSections(String json) {
  try {
    final list = jsonDecode(json) as List<dynamic>;
    final sections = list.map((e) => SectionData.fromJson(e as Map<String, dynamic>)).toList();
    ensureSectionNames(sections);
    return sections;
  } catch (_) {
    return [SectionData.empty()];
  }
}

String encodeSections(List<SectionData> sections) {
  return jsonEncode(sections.map((s) => s.toJson()).toList());
}

String _uuid() {
  return DateTime.now().microsecondsSinceEpoch.toRadixString(36) +
      _chars.substring(0, 4);
}

const String _chars = 'abcdefghijklmnopqrstuvwxyz0123456789';

void ensureSectionNames(List<SectionData> sections) {
  final used = <String>{};
  for (final section in sections) {
    if (section.name.trim().isNotEmpty) {
      used.add(section.name);
    }
  }
  for (var i = 0; i < sections.length; i++) {
    if (sections[i].name.trim().isEmpty) {
      var counter = i + 1;
      var name = 'Section $counter';
      while (used.contains(name)) {
        counter++;
        name = 'Section $counter';
      }
      sections[i].name = name;
      used.add(name);
    }
  }
}

import '../../songs/models/song_models.dart';

class BeatPosition {
  final int bar;
  final int beat;
  final int subdivision;

  const BeatPosition({required this.bar, required this.beat, this.subdivision = 0});

  @override
  bool operator ==(Object other) =>
      other is BeatPosition && bar == other.bar && beat == other.beat && subdivision == other.subdivision;

  @override
  int get hashCode => Object.hash(bar, beat, subdivision);
}

class ChordPlacement {
  final String chord;
  final BeatPosition position;
  final int durationBeats;

  const ChordPlacement({
    required this.chord,
    required this.position,
    this.durationBeats = 1,
  });
}

class Measure {
  final int index;
  final int numerator;
  final int denominator;
  final List<ChordPlacement> chords;
  final String? lyricFragment;

  const Measure({
    required this.index,
    this.numerator = 4,
    this.denominator = 4,
    this.chords = const [],
    this.lyricFragment,
  });

  int get beatCount => numerator;
  String get timeSignature => '$numerator/$denominator';
}

class ChartLayoutModel {
  final String songTitle;
  final String? songKey;
  final int bpm;
  final String timeSignature;
  final List<Measure> measures;
  final Map<String, List<int>> sectionMeasureMap;

  const ChartLayoutModel({
    required this.songTitle,
    this.songKey,
    this.bpm = 120,
    this.timeSignature = '4/4',
    this.measures = const [],
    this.sectionMeasureMap = const {},
  });

  int get totalMeasures => measures.length;

  static ChartLayoutModel fromSection(SectionData section, {String title = '', String? key, int bpm = 120}) {
    final measures = <Measure>[];
    var measureIndex = 0;

    final lines = section.lines.where((l) => l.lyrics.isNotEmpty || l.chords.isNotEmpty).toList();

    for (final line in lines) {
      if (line.isChordLine) {
        final placements = line.chords
            .where((c) => c.isNotEmpty)
            .toList()
            .asMap()
            .entries
            .map((e) => ChordPlacement(
                  chord: e.value,
                  position: BeatPosition(bar: measureIndex, beat: e.key + 1),
                  durationBeats: 1,
                ))
            .toList();
        if (placements.isNotEmpty) {
          measures.add(Measure(
            index: measureIndex,
            chords: placements,
          ));
          measureIndex++;
        }
      } else {
        final placements = line.chords
            .where((c) => c.isNotEmpty)
            .toList()
            .asMap()
            .entries
            .map((e) => ChordPlacement(
                  chord: e.value,
                  position: BeatPosition(bar: measureIndex, beat: e.key + 1),
                  durationBeats: 1,
                ))
            .toList();
        measures.add(Measure(
          index: measureIndex,
          chords: placements,
          lyricFragment: line.lyrics,
        ));
        measureIndex++;
      }
    }

    return ChartLayoutModel(
      songTitle: title,
      songKey: key,
      bpm: bpm,
      measures: measures,
    );
  }
}

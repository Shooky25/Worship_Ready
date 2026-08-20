import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens/app_spacing.dart';
import '../../songs/models/song_models.dart';
import '../models/chart_layout_model.dart';
import 'chord_diagram_painter.dart';


class PerformanceChart extends StatelessWidget {
  final SectionData section;
  final bool showChords;
  final double fontSize;
  final List<String>? chordLibrary;

  const PerformanceChart({
    super.key,
    required this.section,
    this.showChords = true,
    this.fontSize = 24,
    this.chordLibrary,
  });

  @override
  Widget build(BuildContext context) {
    final layout = ChartLayoutModel.fromSection(
      section,
      key: null,
    );
    return _ChartRenderer(
      layout: layout,
      showChords: showChords,
      fontSize: fontSize,
      sectionName: section.name,
      chordLibrary: chordLibrary,
    );
  }
}

class _ChartRenderer extends StatelessWidget {
  final ChartLayoutModel layout;
  final bool showChords;
  final double fontSize;
  final String sectionName;
  final List<String>? chordLibrary;

  const _ChartRenderer({
    required this.layout,
    required this.showChords,
    required this.fontSize,
    required this.sectionName,
    this.chordLibrary,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (layout.measures.length > 4)
            _buildChordIndex(),
          const SizedBox(height: 16),
          ...layout.measures.map((m) => _buildMeasure(m)),
        ],
      ),
    );
  }

  Widget _buildChordIndex() {
    final uniqueChords = <String>{};
    for (final measure in layout.measures) {
      for (final chord in measure.chords) {
        if (chord.chord.isNotEmpty) uniqueChords.add(chord.chord);
      }
    }

    if (uniqueChords.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: uniqueChords.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final chord = uniqueChords.elementAt(index);
          final hasDiagram = chordLibrary?.contains(chord) ?? false;
          return Column(
            children: [
              Text(chord, style: TextStyle(fontSize: fontSize * 0.45, fontWeight: FontWeight.w600, color: AppColors.accent)),
              if (hasDiagram)
                ChordDiagramWidget(
                  fingering: ChordFingering.forChord(chord),
                  size: 60,
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMeasure(Measure measure) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showChords && measure.chords.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Row(
                children: measure.chords.map((c) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Text(
                      c.chord,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: fontSize * 0.85,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accent,
                        height: 1.2,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          if (measure.lyricFragment != null && measure.lyricFragment!.isNotEmpty)
            Text(
              measure.lyricFragment!,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: fontSize,
                color: AppColors.textPrimary,
                height: 1.5,
              ),
            ),
        ],
      ),
    );
  }
}

class ChordGuide extends StatelessWidget {
  final List<String> chords;
  final double size;

  const ChordGuide({super.key, required this.chords, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size + 24,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: chords.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          return ChordDiagramWidget(
            fingering: ChordFingering.forChord(chords[index]),
            size: size,
          );
        },
      ),
    );
  }
}

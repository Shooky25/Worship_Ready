import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../songs/models/song_models.dart';
import '../../songs/utils/chord_numerals.dart';

class ChordLyricDisplay extends StatelessWidget {
  final SectionData? section;
  final int transpose;
  final String? songKey;
  final double fontSize;
  final bool lyricsOnly;

  const ChordLyricDisplay({
    super.key,
    required this.section,
    required this.transpose,
    this.songKey,
    this.fontSize = 28.0,
    this.lyricsOnly = false,
  });

  static const _notes = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'];

  String _formatChord(String chord, int semitones) {
    if (chord.isEmpty) return chord;
    final transposed = _transposeChord(chord, semitones);
    if (songKey != null && songKey!.isNotEmpty) {
      return chordToNumeral(transposed, songKey!);
    }
    return transposed;
  }

  String _transposeChord(String chord, int semitones) {
    if (semitones == 0 || chord.isEmpty) return chord;
    final match = RegExp(r'^([A-G][#b]?)(.*)$').firstMatch(chord);
    if (match == null) return chord;
    final note = match.group(1)!;
    final suffix = match.group(2) ?? '';
    final idx = _notes.indexOf(note);
    if (idx == -1) return chord;
    final newIdx = (idx + semitones + 12) % 12;
    return _notes[newIdx] + suffix;
  }

  @override
  Widget build(BuildContext context) {
    if (section == null || section!.lines.isEmpty) {
      return const Center(
        child: Text('No content', style: TextStyle(color: AppColors.textTertiary)),
      );
    }

    final lines = section!.lines;
    final chordSize = fontSize * 0.5;
    final lyricSize = fontSize * 0.72;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ...lines.map((line) {
          final hasChords = line.chords.isNotEmpty && line.chords.any((c) => c.isNotEmpty);

          return Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (line.lyrics.isNotEmpty)
                  Text(
                    line.lyrics,
                    style: GoogleFonts.firaCode(
                      fontSize: lyricSize,
                      color: AppColors.textPrimary,
                      height: 1.6,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                if (hasChords && !lyricsOnly)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: line.chords.map((chord) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            _formatChord(chord, transpose),
                            style: GoogleFonts.firaCode(
                              fontSize: chordSize,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

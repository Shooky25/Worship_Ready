import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';


class ChordLyricRenderer extends StatelessWidget {
  final String rawSheetData;
  final int activeLineIndex;
  final Function(int)? onLineSelected;
  final bool isInteractive;

  const ChordLyricRenderer({
    Key? key,
    required this.rawSheetData,
    required this.activeLineIndex,
    this.onLineSelected,
    this.isInteractive = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<String> lines = rawSheetData.split('\n');

    return ListView.builder(
      itemCount: lines.length,
      itemBuilder: (context, index) {
        final bool isActive = index == activeLineIndex;
        return GestureDetector(
          onTap: isInteractive && onLineSelected != null 
              ? () => onLineSelected!(index) 
              : null,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
            decoration: BoxDecoration(
              color: isActive ? AppColors.accentMuted : Colors.transparent,
              borderRadius: BorderRadius.circular(6.0),
            ),
            child: _parseAndBuildLine(lines[index], isActive),
          ),
        );
      },
    );
  }

  Widget _parseAndBuildLine(String rawLine, bool isActive) {
    final RegExp regExp = RegExp(r'\[([^\]]+)\]([^\[]*)');
    final Iterable<Match> matches = regExp.allMatches(rawLine);

    if (matches.isEmpty) {
      return Text(
        rawLine,
        style: TextStyle(fontSize: 16.0, color: isActive ? AppColors.accent : AppColors.textPrimary),
      );
    }

    List<Widget> structuralSegments = [];

    for (var match in matches) {
      final String chord = match.group(1) ?? '';
      final String lyric = match.group(2) ?? '';

      structuralSegments.add(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              chord,
              style: TextStyle(
                fontSize: 14.0,
                fontWeight: FontWeight.bold,
                color: isActive ? AppColors.accent : Colors.redAccent,
              ),
            ),
            Text(
              lyric.isEmpty ? ' ' : lyric,
              style: TextStyle(
                fontSize: 16.0,
                color: isActive ? AppColors.accent : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      );
    }

    return Wrap(
      spacing: 4.0,
      runSpacing: 8.0,
      children: structuralSegments,
    );
  }
}

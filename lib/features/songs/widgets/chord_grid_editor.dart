import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class ChordGridEditor extends StatelessWidget {
  final List<String> chords;
  final int barsPerLine;
  final ValueChanged<List<String>> onChanged;

  const ChordGridEditor({
    super.key,
    required this.chords,
    required this.barsPerLine,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final positions = barsPerLine * 2;

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Wrap(
        spacing: 0,
        runSpacing: 4,
        children: List.generate(positions, (i) {
          final isBarStart = i % 2 == 0;
          final chord = i < chords.length ? chords[i] : '';
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isBarStart && i > 0)
                Container(
                  width: 1,
                  height: 32,
                  color: AppColors.divider,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                ),
              SizedBox(
                width: 44,
                height: 32,
                child: TextField(
                  controller: TextEditingController(text: chord)
                    ..selection = TextSelection.collapsed(offset: chord.length),
                  textCapitalization: TextCapitalization.characters,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: AppColors.accent),
                  decoration: InputDecoration(
                    contentPadding: EdgeInsets.zero,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4),
                      borderSide: chord.isEmpty
                          ? BorderSide(color: AppColors.divider, style: BorderStyle.solid)
                          : BorderSide.none,
                    ),
                    filled: true,
                    fillColor: chord.isEmpty ? AppColors.surface : Colors.transparent,
                  ),
                  onChanged: (val) {
                    final updated = List<String>.from(chords);
                    while (updated.length <= i) updated.add('');
                    updated[i] = val.toUpperCase();
                    onChanged(updated);
                  },
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../models/song_models.dart';
import 'chord_grid_editor.dart';

class LineEditor extends StatelessWidget {
  final LineData line;
  final int barsPerLine;
  final ValueChanged<LineData> onChanged;
  final VoidCallback onDelete;
  final bool canDelete;

  const LineEditor({
    super.key,
    required this.line,
    required this.barsPerLine,
    required this.onChanged,
    required this.onDelete,
    this.canDelete = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: line.isChordLine,
                  onChanged: (val) {
                    if (val == true) {
                      onChanged(LineData(
                        id: line.id,
                        lyrics: line.lyrics,
                        chords: line.lyrics
                            .split(RegExp(r'\s+'))
                            .where((c) => c.isNotEmpty)
                            .toList(),
                        isChordLine: true,
                      ));
                    } else {
                      onChanged(LineData(
                        id: line.id,
                        lyrics: line.chords.where((c) => c.isNotEmpty).join(' '),
                        chords: [],
                        isChordLine: false,
                      ));
                    }
                  },
                  side: const BorderSide(color: AppColors.textTertiary),
                  checkColor: AppColors.accent,
                  fillColor: WidgetStateProperty.resolveWith((_) => Colors.transparent),
                ),
              ),
              const SizedBox(width: 4),
              const Text('C', style: TextStyle(color: AppColors.textTertiary, fontSize: 11)),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  key: ValueKey('${line.id}_${line.isChordLine}'),
                  controller: TextEditingController(text: line.isChordLine ? line.chords.join(' ') : line.lyrics)
                    ..selection = TextSelection.collapsed(offset: (line.isChordLine ? line.chords.join(' ') : line.lyrics).length),
                  style: TextStyle(
                    fontSize: 14,
                    color: line.isChordLine ? AppColors.accent : null,
                  ),
                  decoration: InputDecoration(
                    hintText: line.isChordLine ? 'Am  C  G...' : 'Lyrics...',
                    hintStyle: TextStyle(color: line.isChordLine ? AppColors.accent.withValues(alpha: 0.3) : AppColors.textTertiary),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    isDense: true,
                  ),
                  onChanged: line.isChordLine
                      ? (val) {
                          final parsed = val
                              .split(RegExp(r'\s+'))
                              .where((c) => c.isNotEmpty)
                              .toList();
                          onChanged(LineData(
                            id: line.id,
                            lyrics: line.lyrics,
                            chords: parsed,
                            isChordLine: true,
                          ));
                        }
                      : (val) => onChanged(LineData(
                            id: line.id,
                            lyrics: val,
                            chords: line.chords,
                            isChordLine: false,
                          )),
                ),
              ),
              if (canDelete)
                IconButton(
                  icon: const Icon(Icons.close, size: 16),
                  onPressed: onDelete,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  color: AppColors.textTertiary,
                ),
            ],
          ),
          if (line.isChordLine)
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 28),
              child: SizedBox(
                width: double.infinity,
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: line.chords.where((c) => c.isNotEmpty).map((c) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(c, style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.accent,
                        fontWeight: FontWeight.bold,
                      )),
                    );
                  }).toList(),
                ),
              ),
            )
          else
            ChordGridEditor(
              chords: line.chords,
              barsPerLine: barsPerLine,
              onChanged: (chords) => onChanged(LineData(
                id: line.id,
                lyrics: line.lyrics,
                chords: chords,
                isChordLine: false,
              )),
            ),
        ],
      ),
    );
  }
}

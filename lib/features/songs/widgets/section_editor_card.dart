import 'package:flutter/material.dart';
import '../models/song_models.dart';
import 'line_editor.dart';

class SectionEditorCard extends StatefulWidget {
  final SectionData section;
  final int barsPerLine;
  final ValueChanged<SectionData> onChanged;
  final VoidCallback onDelete;
  final int index;

  const SectionEditorCard({
    super.key,
    required this.section,
    required this.barsPerLine,
    required this.onChanged,
    required this.onDelete,
    required this.index,
  });

  @override
  State<SectionEditorCard> createState() => _SectionEditorCardState();
}

class _SectionEditorCardState extends State<SectionEditorCard> {
  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.section.name);
  }

  @override
  void didUpdateWidget(SectionEditorCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.section.name != widget.section.name &&
        _nameController.text != widget.section.name) {
      final newLength = widget.section.name.length;
      _nameController.text = widget.section.name;
      _nameController.selection = TextSelection.collapsed(offset: newLength);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final section = widget.section;
    final index = widget.index;
    final barsPerLine = widget.barsPerLine;

    return Card(
      color: const Color(0xFF1C1C1E),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.drag_handle, color: Colors.grey, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    decoration: InputDecoration(
                      hintText: _defaultName(index),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 4),
                      isDense: true,
                    ),
                    onChanged: (val) => widget.onChanged(SectionData(
                      id: section.id,
                      name: val,
                      lines: section.lines,
                    )),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 18),
                  onPressed: widget.onDelete,
                  color: Colors.red.shade300,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...section.lines.asMap().entries.map((entry) {
              final i = entry.key;
              final line = entry.value;
              return LineEditor(
                line: line,
                barsPerLine: barsPerLine,
                canDelete: section.lines.length > 1,
                onChanged: (updated) {
                  final lines = List<LineData>.from(section.lines);
                  lines[i] = updated;
                  widget.onChanged(SectionData(
                    id: section.id,
                    name: section.name,
                    lines: lines,
                  ));
                },
                onDelete: () {
                  final lines = List<LineData>.from(section.lines);
                  lines.removeAt(i);
                  widget.onChanged(SectionData(
                    id: section.id,
                    name: section.name,
                    lines: lines,
                  ));
                },
              );
            }),
            TextButton.icon(
              onPressed: () {
                widget.onChanged(SectionData(
                  id: section.id,
                  name: section.name,
                  lines: [...section.lines, LineData.empty()],
                ));
              },
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add line', style: TextStyle(fontSize: 13)),
            ),
          ],
        ),
      ),
    );
  }

  static String _defaultName(int index) {
    const defaults = ['Verse 1', 'Chorus', 'Verse 2', 'Bridge', 'Outro'];
    return index < defaults.length ? defaults[index] : 'Section ${index + 1}';
  }
}

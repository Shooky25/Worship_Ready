import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' show Value;
import '../../../core/database/app_database.dart';
import '../../../core/providers/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../models/song_models.dart';
import '../utils/text_song_parser.dart';

class TextSongEditorView extends ConsumerStatefulWidget {
  final int? songId;

  const TextSongEditorView({super.key, this.songId});

  @override
  ConsumerState<TextSongEditorView> createState() => _TextSongEditorViewState();
}

class _TextSongEditorViewState extends ConsumerState<TextSongEditorView> {
  final _textController = TextEditingController();
  final _titleController = TextEditingController();
  final _artistController = TextEditingController();
  final _keyController = TextEditingController();

  int _step = 0;
  int _defaultBpm = 120;
  String _timeSignature = '4/4';

  List<String> _lines = [];
  final List<_SectionRange> _sections = [];
  int? _selStart;
  int? _selEnd;

  @override
  void initState() {
    super.initState();
    if (widget.songId != null) _loadSong();
  }

  @override
  void dispose() {
    _textController.dispose();
    _titleController.dispose();
    _artistController.dispose();
    _keyController.dispose();
    super.dispose();
  }

  Future<void> _loadSong() async {
    final dao = ref.read(songsDaoProvider);
    final song = await dao.getSongById(widget.songId!);
    if (song == null || !mounted) return;
    _titleController.text = song.title;
    _artistController.text = song.artist ?? '';
    _keyController.text = song.musicalKey ?? '';
    _defaultBpm = song.defaultBpm;
    _timeSignature = song.timeSignature;

    final sections = parseSections(song.sections);
    final buffer = StringBuffer();
    final loadedRanges = <_SectionRange>[];

    for (final section in sections) {
      final startLine = buffer.toString().split('\n').where((l) => l.trim().isNotEmpty).length;
      for (final line in section.lines) {
        if (line.lyrics.isNotEmpty) buffer.writeln(line.lyrics);
        if (line.chords.isNotEmpty && line.chords.any((c) => c.isNotEmpty)) {
          buffer.writeln(line.chords.join(' '));
        }
      }
      final endLine = buffer.toString().split('\n').where((l) => l.trim().isNotEmpty).length - 1;
      if (endLine >= startLine) {
        loadedRanges.add(_SectionRange(
          start: startLine,
          end: endLine,
          name: section.name,
        ));
      }
    }

    _textController.text = buffer.toString().trim();
    _parseTextToLines();
    setState(() {
      _sections.clear();
      _sections.addAll(loadedRanges);
      _step = 1;
    });
  }

  void _parseTextToLines() {
    _lines = _textController.text.split('\n').where((l) => l.trim().isNotEmpty).toList();
  }

  bool _lineInSection(int lineIndex) {
    return _sections.any((s) => lineIndex >= s.start && lineIndex <= s.end);
  }

  _SectionRange? _sectionForLine(int lineIndex) {
    for (final s in _sections) {
      if (lineIndex >= s.start && lineIndex <= s.end) return s;
    }
    return null;
  }

  int? _selectionLow;
  int? _selectionHigh;

  void _onLineTap(int lineIndex) {
    if (_lineInSection(lineIndex)) {
      final section = _sectionForLine(lineIndex);
      if (section != null) _editSectionName(_sections.indexOf(section));
      return;
    }

    if (_selStart == null) {
      setState(() {
        _selStart = lineIndex;
        _selEnd = null;
        _selectionLow = lineIndex;
        _selectionHigh = lineIndex;
      });
    } else {
      final start = _selStart!;
      final end = lineIndex;
      final low = start < end ? start : end;
      final high = start < end ? end : start;

      final overlap = _sections.any((s) => !(high < s.start || low > s.end));
      if (overlap) {
        setState(() {
          _selStart = null;
          _selEnd = null;
          _selectionLow = null;
          _selectionHigh = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Overlaps existing section')),
        );
        return;
      }

      setState(() {
        _selEnd = lineIndex;
        _selectionLow = low;
        _selectionHigh = high;
      });
      _nameNewSection(low, high);
    }
  }

  void _nameNewSection(int start, int end) {
    final controller = TextEditingController();
    final suggestions = ['Verse 1', 'Verse 2', 'Chorus', 'Chorus 2', 'Bridge', 'Pre-Chorus', 'Outro', 'Intro', 'Tag'];
    final existingNames = _sections.map((s) => s.name).where((n) => n.isNotEmpty).toList();
    final available = suggestions.where((s) => !existingNames.contains(s)).toList();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Name this section', style: TextStyle(color: AppColors.textPrimary, fontSize: 16)),
        content: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.accentGold.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.accentGold.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${end - start + 1} lines selected',
                        style: const TextStyle(color: AppTheme.accentGold, fontSize: 11),
                      ),
                      const SizedBox(height: 6),
                      ..._lines.sublist(start, end + 1).take(3).map((l) => Text(
                            l,
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontFamily: 'monospace'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          )),
                      if (end - start + 1 > 3)
                        Text('... +${end - start + 1 - 3} more',
                            style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  autofocus: true,
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'e.g. Verse 1, Chorus...',
                    hintStyle: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                    enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.borderSubtle!)),
                    focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.accentGold)),
                  ),
                  onSubmitted: (_) {
                    final name = controller.text.trim();
                    Navigator.pop(ctx);
                    _confirmNewSection(start, end, name);
                  },
                ),
                const SizedBox(height: 12),
                if (available.isNotEmpty)
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: available.map((name) {
                      return GestureDetector(
                        onTap: () => controller.text = name,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppTheme.accentGold.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(name, style: const TextStyle(color: AppTheme.accentGold, fontSize: 12)),
                        ),
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _selStart = null;
                _selEnd = null;
                _selectionLow = null;
                _selectionHigh = null;
              });
            },
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textTertiary)),
          ),
          TextButton(
            onPressed: () {
              final name = controller.text.trim();
              Navigator.pop(ctx);
              _confirmNewSection(start, end, name);
            },
            child: const Text('Create', style: TextStyle(color: AppTheme.accentGold)),
          ),
        ],
      ),
    );
  }

  void _confirmNewSection(int start, int end, String name) {
    setState(() {
      _sections.add(_SectionRange(start: start, end: end, name: name));
      _selStart = null;
      _selEnd = null;
      _selectionLow = null;
      _selectionHigh = null;
    });
  }

  void _editSectionName(int sectionIndex) {
    final section = _sections[sectionIndex];
    final controller = TextEditingController(text: section.name);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Rename Section', style: TextStyle(color: AppColors.textPrimary, fontSize: 16)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
          decoration: const InputDecoration(
            hintText: 'Section name',
            hintStyle: TextStyle(color: AppTheme.textTertiary),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textTertiary)),
          ),
          TextButton(
            onPressed: () {
              final name = controller.text.trim();
              Navigator.pop(ctx);
              if (name.isNotEmpty) {
                setState(() => _sections[sectionIndex].name = name);
              }
            },
            child: const Text('Save', style: TextStyle(color: AppTheme.accentGold)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() => _sections.removeAt(sectionIndex));
            },
            child: const Text('Remove', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  List<_SectionGroup> _buildSections() {
    if (_sections.isEmpty && _lines.isNotEmpty) {
      return [_SectionGroup(name: '', lines: _lines)];
    }

    final sorted = List<_SectionRange>.from(_sections)
      ..sort((a, b) => a.start.compareTo(b.start));

    final groups = <_SectionGroup>[];
    for (final s in sorted) {
      final sectionLines = _lines.sublist(s.start, (s.end + 1).clamp(s.start, _lines.length));
      if (sectionLines.isNotEmpty) {
        groups.add(_SectionGroup(
          name: s.name.isNotEmpty ? s.name : 'Section ${groups.length + 1}',
          lines: sectionLines,
        ));
      }
    }

    final ungroupedStart = sorted.isEmpty ? 0 : sorted.last.end + 1;
    if (ungroupedStart < _lines.length) {
      groups.add(_SectionGroup(
        name: '',
        lines: _lines.sublist(ungroupedStart),
      ));
    }

    return groups;
  }

  void _save() async {
    final groups = _buildSections();
    final sectionData = groups.map((g) {
      final lines = g.lines.map((line) {
        return LineData(
          id: generateId(),
          lyrics: line,
          chords: const [],
          isChordLine: false,
        );
      }).toList();
      return SectionData(id: generateId(), name: g.name, lines: lines);
    }).toList();
    ensureSectionNames(sectionData);

    final dao = ref.read(songsDaoProvider);
    final sectionsJson = encodeSections(sectionData);
    final title = _titleController.text.trim().isNotEmpty
        ? _titleController.text.trim()
        : 'Untitled';

    try {
      if (widget.songId == null) {
        await dao.insertSong(SongsCompanion.insert(
          title: title,
          artist: Value<String?>(
              _artistController.text.trim().isEmpty ? null : _artistController.text.trim()),
          musicalKey: Value<String?>(
              _keyController.text.trim().isEmpty ? null : _keyController.text.trim()),
          defaultBpm: Value(_defaultBpm),
          timeSignature: Value(_timeSignature),
          barsPerLine: const Value(4),
          sections: Value(sectionsJson),
        ));
      } else {
        final existing = await dao.getSongById(widget.songId!);
        if (existing != null) {
          final updated = existing.copyWith(
            title: title,
            artist: Value<String?>(
                _artistController.text.trim().isEmpty ? null : _artistController.text.trim()),
            musicalKey: Value<String?>(
                _keyController.text.trim().isEmpty ? null : _keyController.text.trim()),
            defaultBpm: _defaultBpm,
            timeSignature: _timeSignature,
            barsPerLine: 4,
            sections: sectionsJson,
          );
          await dao.updateSong(updated);
        }
      }
      ref.read(songSaveVersionProvider.notifier).state++;
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(
          _step == 0 ? 'Paste lyrics' : 'Wrap into sections',
          style: const TextStyle(fontSize: 15),
        ),
        actions: [
          if (_step == 1)
            TextButton(
              onPressed: () => setState(() => _step = 0),
              child: const Text('Back', style: TextStyle(color: AppTheme.textTertiary)),
            ),
        ],
      ),
      body: _step == 0 ? _buildPasteStep() : _buildWrapStep(),
    );
  }

  Widget _buildPasteStep() {
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _textController,
                maxLines: null,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontFamily: 'monospace',
                  height: 1.5,
                ),
                decoration: InputDecoration(
                  hintText:
                      'Paste your lyrics here.\n\nChords and lyrics together — just paste the whole thing.',
                  hintStyle: TextStyle(color: AppTheme.textMuted, fontFamily: 'monospace', height: 1.5),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: AppColors.background,
            border: Border(top: BorderSide(color: AppColors.divider)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _titleController,
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        labelStyle: TextStyle(color: AppTheme.textTertiary, fontSize: 13),
                        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.divider)),
                        contentPadding: EdgeInsets.symmetric(vertical: 8),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _artistController,
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                      decoration: const InputDecoration(
                        labelText: 'Artist',
                        labelStyle: TextStyle(color: AppTheme.textTertiary, fontSize: 13),
                        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.divider)),
                        contentPadding: EdgeInsets.symmetric(vertical: 8),
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  SizedBox(
                    width: 60,
                    child: TextFormField(
                      initialValue: '$_defaultBpm',
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'BPM',
                        labelStyle: TextStyle(color: AppTheme.textTertiary, fontSize: 13),
                        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.divider)),
                        contentPadding: EdgeInsets.symmetric(vertical: 8),
                        isDense: true,
                      ),
                      onChanged: (v) => _defaultBpm = int.tryParse(v) ?? 120,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _keyController,
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                      decoration: const InputDecoration(
                        labelText: 'Key (optional)',
                        labelStyle: TextStyle(color: AppTheme.textTertiary, fontSize: 13),
                        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.divider)),
                        contentPadding: EdgeInsets.symmetric(vertical: 8),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 72,
                    child: DropdownButtonFormField<String>(
                      value: _timeSignature,
                      decoration: const InputDecoration(
                        labelText: 'Time',
                        labelStyle: TextStyle(color: AppTheme.textTertiary, fontSize: 13),
                        contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                        isDense: true,
                      ),
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                      dropdownColor: AppColors.surface,
                      items: ['4/4', '3/4', '6/8', '2/4'].map((ts) {
                        return DropdownMenuItem(value: ts, child: Text(ts));
                      }).toList(),
                      onChanged: (v) => setState(() => _timeSignature = v ?? '4/4'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    final text = _textController.text.trim();
                    if (text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Paste your lyrics first')),
                      );
                      return;
                    }
                    _parseTextToLines();
                    setState(() => _step = 1);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentGold,
                    foregroundColor: const Color(0xFF1A1200),
                  ),
                  child: const Text('Wrap into sections',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWrapStep() {
    final previewGroups = _buildSections();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            _selStart == null
                ? 'Tap a line to start selecting a section'
                : 'Tap another line to finish selection',
            style: TextStyle(
              color: _selStart == null ? AppTheme.textSecondary : AppTheme.accentGold,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _lines.length,
            itemBuilder: (context, lineIndex) {
              final inSection = _lineInSection(lineIndex);
              final section = _sectionForLine(lineIndex);
              final sectionIndex = section != null ? _sections.indexOf(section) : -1;
              final isFirstInSection = section != null && lineIndex == section.start;
              final isLastInSection = section != null && lineIndex == section.end;

              final isSelCursor = lineIndex == _selStart;
              final isSelRange = _selectionLow != null &&
                  _selectionHigh != null &&
                  lineIndex >= _selectionLow! &&
                  lineIndex <= _selectionHigh!;

              Color bgColor = Colors.transparent;
              Color borderColor = Colors.transparent;
              double borderLeft = 0;
              double borderRadius = 0;

              if (isSelRange && !inSection) {
                bgColor = AppTheme.accentGold.withValues(alpha: 0.10);
                borderColor = AppTheme.accentGold.withValues(alpha: 0.5);
                borderLeft = 3;
                borderRadius = 6;
              } else if (inSection) {
                bgColor = AppColors.surface.withValues(alpha: 0.6);
                borderColor = AppColors.outline.withValues(alpha: 0.4);
                borderLeft = 3;
                borderRadius = 6;
              }

              return GestureDetector(
                onTap: () => _onLineTap(lineIndex),
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 1.5),
                  padding: const EdgeInsets.only(left: 6),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(borderRadius),
                    border: Border(
                      left: BorderSide(color: borderColor, width: borderLeft),
                    ),
                  ),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (isFirstInSection)
                          GestureDetector(
                            onTap: () => _editSectionName(sectionIndex),
                            child: Container(
                              width: 80,
                              margin: const EdgeInsets.only(right: 6),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                section!.name.isNotEmpty ? section.name : 'Name',
                                style: TextStyle(
                                  color: section.name.isNotEmpty
                                      ? AppColors.accent
                                      : AppTheme.textMuted,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                        else if (inSection)
                          const SizedBox(width: 86)
                        else
                          const SizedBox(width: 6),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: isSelCursor ? 8 : 6,
                            ),
                            child: isSelCursor
                                ? Row(
                                    children: [
                                      Container(
                                        width: 3,
                                        height: 20,
                                        decoration: BoxDecoration(
                                          color: AppTheme.accentGold,
                                          borderRadius: BorderRadius.circular(2),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'selecting...',
                                        style: TextStyle(
                                          color: AppTheme.accentGold.withValues(alpha: 0.7),
                                          fontSize: 12,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ],
                                  )
                                : Text(
                                    _lines[lineIndex],
                                    style: TextStyle(
                                      color: inSection
                                          ? AppColors.textPrimary
                                          : isSelRange
                                              ? AppTheme.accentGold
                                              : AppColors.textSecondary,
                                      fontSize: 14,
                                      fontFamily: 'monospace',
                                      height: 1.4,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (_selStart != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: GestureDetector(
              onTap: () => setState(() {
                _selStart = null;
                _selEnd = null;
                _selectionLow = null;
                _selectionHigh = null;
              }),
              child: Text(
                'Cancel selection',
                style: TextStyle(color: AppTheme.textTertiary, fontSize: 12),
              ),
            ),
          ),
        if (_sections.isNotEmpty || previewGroups.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                Icon(Icons.check_circle, size: 14, color: Colors.green[400]),
                const SizedBox(width: 6),
                Text(
                  '${_sections.length} section${_sections.length == 1 ? '' : 's'} defined',
                  style: TextStyle(color: Colors.green[400], fontSize: 12),
                ),
              ],
            ),
          ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentGold,
                foregroundColor: const Color(0xFF1A1200),
              ),
              child: const Text('Save song', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionRange {
  int start;
  int end;
  String name;

  _SectionRange({required this.start, required this.end, required this.name});
}

class _SectionGroup {
  final String name;
  final List<String> lines;

  _SectionGroup({required this.name, required this.lines});
}

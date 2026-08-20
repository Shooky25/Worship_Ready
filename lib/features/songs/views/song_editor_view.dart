import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' show Value;
import '../../../core/database/app_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/providers.dart';
import '../models/song_models.dart';
import '../widgets/section_editor_card.dart';
import '../utils/undo_history.dart' as undo;

class SongEditorView extends ConsumerStatefulWidget {
  final int? songId;

  const SongEditorView({super.key, this.songId});

  @override
  ConsumerState<SongEditorView> createState() => _SongEditorViewState();
}

class _SongEditorViewState extends ConsumerState<SongEditorView> {
  final _formKey = GlobalKey<FormState>();
  late String _title;
  late String _artist;
  late String _key;
  late int _defaultBpm;
  late String _timeSignature;
  late int _barsPerLine;
  late List<SectionData> _sections;
  bool _isSaving = false;
  bool _showPreview = false;
  final _undoHistory = undo.UndoHistory<List<SectionData>>();

  List<SectionData> _deepCopySections(List<SectionData> sections) {
    return sections.map((s) => SectionData.fromJson(s.toJson())).toList();
  }

  static const _commonKeys = [
    'C', 'G', 'D', 'A', 'E', 'F', 'Bb', 'Eb',
    'Am', 'Em', 'Bm', 'F#m', 'Dm', 'Gm', 'Cm',
  ];

  @override
  void initState() {
    super.initState();
    _title = '';
    _artist = '';
    _key = '';
    _defaultBpm = 120;
    _timeSignature = '4/4';
    _barsPerLine = 4;
    _sections = [SectionData.empty()];

    if (widget.songId != null) {
      _loadSong();
    }
  }

  Future<void> _loadSong() async {
    final dao = ref.read(songsDaoProvider);
    final song = await dao.getSongById(widget.songId!);
    if (song == null || !mounted) return;
    setState(() {
      _title = song.title;
      _artist = song.artist ?? '';
      _key = song.musicalKey ?? '';
      _defaultBpm = song.defaultBpm;
      _timeSignature = song.timeSignature;
      _barsPerLine = song.barsPerLine;
      _sections = parseSections(song.sections);
    });
  }

  void _addSection() {
    _undoHistory.push(_deepCopySections(_sections));
    setState(() => _sections.add(SectionData.empty()));
  }

  void _removeSection(int index) {
    if (_sections.length > 1) {
      _undoHistory.push(_deepCopySections(_sections));
      setState(() => _sections.removeAt(index));
    }
  }

  void _undo() {
    final previous = _undoHistory.undo(_deepCopySections(_sections));
    if (previous != null) setState(() => _sections = previous);
  }

  void _redo() {
    final next = _undoHistory.redo(_deepCopySections(_sections));
    if (next != null) setState(() => _sections = next);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final dao = ref.read(songsDaoProvider);
    final sectionsJson = encodeSections(_sections);

    try {
      if (widget.songId == null) {
        await dao.insertSong(SongsCompanion.insert(
          title: _title,
          artist: Value(_artist.isEmpty ? null : _artist),
          musicalKey: Value(_key.isEmpty ? null : _key),
          defaultBpm: Value(_defaultBpm),
          timeSignature: Value(_timeSignature),
          barsPerLine: Value(_barsPerLine),
          sections: Value(sectionsJson),
        ));
        if (mounted) Navigator.pop(context);
      } else {
        final existing = await dao.getSongById(widget.songId!);
        if (existing != null) {
          final updated = existing.copyWith(
            title: _title,
            artist: Value<String?>(_artist.isEmpty ? null : _artist),
            musicalKey: Value<String?>(_key.isEmpty ? null : _key),
            defaultBpm: _defaultBpm,
            timeSignature: _timeSignature,
            barsPerLine: _barsPerLine,
            sections: sectionsJson,
          );
          await dao.updateSong(updated);
        }
        if (mounted) Navigator.pop(context);
      }
      ref.read(songSaveVersionProvider.notifier).state++;
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.songId == null ? 'New Song' : 'Edit Song'),
        actions: [
          IconButton(
            icon: const Icon(Icons.undo),
            onPressed: _undoHistory.canUndo ? _undo : null,
            tooltip: 'Undo',
          ),
          IconButton(
            icon: const Icon(Icons.redo),
            onPressed: _undoHistory.canRedo ? _redo : null,
            tooltip: 'Redo',
          ),
          IconButton(
            icon: Icon(_showPreview ? Icons.edit : Icons.visibility),
            onPressed: () => setState(() => _showPreview = !_showPreview),
            tooltip: _showPreview ? 'Edit' : 'Preview',
          ),
        ],
      ),
      body: _showPreview ? _buildPreview() : _buildEditor(),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: const Color(0xFF1A1200),
              ),
              child: _isSaving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEditor() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            initialValue: _title,
            decoration: const InputDecoration(labelText: 'Title *'),
            validator: (v) => v == null || v.trim().isEmpty ? 'Title is required' : null,
            onChanged: (v) => _title = v,
          ),
          const SizedBox(height: 12),
          TextFormField(
            initialValue: _artist,
            decoration: const InputDecoration(labelText: 'Artist'),
            onChanged: (v) => _artist = v,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: _defaultBpm.toString(),
                  decoration: const InputDecoration(labelText: 'BPM'),
                  keyboardType: TextInputType.number,
                  onChanged: (v) => _defaultBpm = int.tryParse(v) ?? 120,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _timeSignature,
                  decoration: const InputDecoration(labelText: 'Time'),
                  items: ['4/4', '3/4', '6/8', '2/4'].map((ts) {
                    return DropdownMenuItem(value: ts, child: Text(ts));
                  }).toList(),
                  onChanged: (v) => setState(() => _timeSignature = v ?? '4/4'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  initialValue: _barsPerLine.toString(),
                  decoration: const InputDecoration(labelText: 'Bars/line'),
                  keyboardType: TextInputType.number,
                  onChanged: (v) => setState(() => _barsPerLine = (int.tryParse(v) ?? 4).clamp(1, 8)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _key.isEmpty ? null : _key,
            decoration: const InputDecoration(labelText: 'Key'),
            hint: const Text('None (show chords)', style: TextStyle(color: AppColors.textTertiary)),
            isExpanded: true,
            items: _commonKeys.map((k) {
              return DropdownMenuItem(value: k, child: Text(k));
            }).toList(),
            onChanged: (v) => setState(() => _key = v ?? ''),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Text('Sections', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const Spacer(),
              TextButton.icon(
                onPressed: _addSection,
                icon: const Icon(Icons.add),
                label: const Text('Add section'),
              ),
            ],
          ),
          ..._sections.asMap().entries.map((entry) {
            final i = entry.key;
            final section = entry.value;
            return SectionEditorCard(
              section: section,
              barsPerLine: _barsPerLine,
              index: i,
              onChanged: (updated) {
                _undoHistory.push(_deepCopySections(_sections));
                setState(() => _sections[i] = updated);
              },
              onDelete: () => _removeSection(i),
            );
          }),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildPreview() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          if (_artist.isNotEmpty) Text(_artist, style: const TextStyle(color: AppColors.textTertiary, fontSize: 16)),
          const SizedBox(height: 16),
          ..._sections.map((section) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (section.name.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(section.name,
                          style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold)),
                    ),
                  ...section.lines.map((line) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(line.lyrics, style: const TextStyle(fontSize: 15)),
                          if (line.chords.any((c) => c.isNotEmpty))
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Row(children: line.chords.map((c) => SizedBox(
                                width: 48,
                                child: Text(c, style: const TextStyle(color: AppColors.accent, fontSize: 12)),
                              )).toList()),
                            ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

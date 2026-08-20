import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:just_audio/just_audio.dart';
import 'package:drift/drift.dart' show Value;
import '../../../core/database/app_database.dart';
import '../../../core/providers/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../models/song_models.dart';

class BackingTrackSettingsView extends ConsumerStatefulWidget {
  final Song song;

  const BackingTrackSettingsView({super.key, required this.song});

  @override
  ConsumerState<BackingTrackSettingsView> createState() => _BackingTrackSettingsViewState();
}

class _BackingTrackSettingsViewState extends ConsumerState<BackingTrackSettingsView> {
  late AudioPlayer _previewPlayer;
  Timer? _positionTimer;

  String? _trackPath;
  String? _trackName;
  double _offset = 0.0;
  double _intro = 0.0;
  List<SectionTimestamp> _timestamps = [];
  bool _isPreviewing = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  @override
  void initState() {
    super.initState();
    _previewPlayer = AudioPlayer();
    _trackPath = widget.song.backingTrackPath;
    _trackName = _trackPath != null ? _trackPath!.split('/').last : null;
    _offset = widget.song.backingTrackOffset ?? 0.0;
    _intro = widget.song.backingTrackIntroDuration ?? 0.0;
    _timestamps = parseSectionTimestamps(widget.song.backingTrackSectionMap);
    _previewPlayer.positionStream.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    _previewPlayer.durationStream.listen((d) {
      if (mounted && d != null) setState(() => _duration = d);
    });
  }

  @override
  void dispose() {
    _positionTimer?.cancel();
    _previewPlayer.dispose();
    super.dispose();
  }

  Future<void> _pickTrack() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'm4a', 'aac', 'ogg'],
    );
    if (result == null || result.files.isEmpty) return;
    final path = result.files.first.path;
    if (path == null) return;
    setState(() {
      _trackPath = path;
      _trackName = result.files.first.name;
    });
  }

  void _removeTrack() {
    setState(() {
      _trackPath = null;
      _trackName = null;
      _offset = 0.0;
      _intro = 0.0;
      _timestamps = [];
    });
  }

  Future<void> _togglePreview() async {
    if (_trackPath == null || !File(_trackPath!).existsSync()) return;
    if (_isPreviewing) {
      await _previewPlayer.stop();
      setState(() => _isPreviewing = false);
      _positionTimer?.cancel();
    } else {
      try {
        await _previewPlayer.setAudioSource(AudioSource.uri(Uri.file(_trackPath!)));
        if (_offset > 0) {
          await _previewPlayer.seek(Duration(milliseconds: (_offset * 1000).round()));
        }
        await _previewPlayer.play();
        setState(() => _isPreviewing = true);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not play preview')),
          );
        }
      }
    }
  }

  void _markSection(int sectionIndex) {
    final posSeconds = _position.inMilliseconds / 1000.0;
    final sectionId = _getSectionId(sectionIndex);
    if (sectionId == null) return;

    final existing = _timestamps.indexWhere((t) => t.sectionId == sectionId);
    if (existing >= 0) {
      _timestamps[existing].timestamp = posSeconds;
    } else {
      _timestamps.add(SectionTimestamp(sectionId: sectionId, timestamp: posSeconds));
    }
    setState(() {});
  }

  String? _getSectionId(int sectionIndex) {
    final sections = parseSections(widget.song.sections);
    if (sectionIndex < 0 || sectionIndex >= sections.length) return null;
    return sections[sectionIndex].id;
  }

  String? _getSectionName(int sectionIndex) {
    final sections = parseSections(widget.song.sections);
    if (sectionIndex < 0 || sectionIndex >= sections.length) return null;
    return sections[sectionIndex].name;
  }

  double? _getTimestampForSection(int sectionIndex) {
    final sectionId = _getSectionId(sectionIndex);
    if (sectionId == null) return null;
    final match = _timestamps.where((t) => t.sectionId == sectionId);
    return match.isNotEmpty ? match.first.timestamp : null;
  }

  Future<void> _save() async {
    final songsDao = ref.read(songsDaoProvider);
    final updated = widget.song.copyWith(
      backingTrackPath: Value<String?>(_trackPath),
      backingTrackOffset: Value<double?>(_offset),
      backingTrackIntroDuration: Value<double?>(_intro),
      backingTrackSectionMap: Value<String?>(encodeSectionTimestamps(_timestamps)),
    );
    await songsDao.updateSong(updated);
    if (mounted) Navigator.pop(context);
  }

  String _formatTime(Duration d) {
    final secs = d.inSeconds.remainder(60);
    final mins = d.inMinutes;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final sections = parseSections(widget.song.sections);
    final hasTrack = _trackPath != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Backing Track Settings', style: TextStyle(fontSize: 15)),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Save', style: TextStyle(color: AppTheme.accentGold)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTrackSelector(hasTrack),
            const SizedBox(height: 24),
            if (hasTrack) _buildSliders(),
            if (hasTrack) const SizedBox(height: 24),
            if (hasTrack) _buildPreviewControls(),
            if (hasTrack && sections.isNotEmpty) ...[
              const SizedBox(height: 24),
              _buildSectionMap(sections),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTrackSelector(bool hasTrack) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.audiotrack, color: Colors.green, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _trackName ?? 'No backing track selected',
                  style: TextStyle(
                    color: hasTrack ? AppColors.textPrimary : AppColors.textTertiary,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.file_upload, size: 16),
                label: const Text('Change', style: TextStyle(fontSize: 12)),
                onPressed: _pickTrack,
              ),
              const SizedBox(width: 8),
              if (hasTrack)
                OutlinedButton.icon(
                  icon: const Icon(Icons.delete, size: 16),
                  label: const Text('Remove', style: TextStyle(fontSize: 12, color: Colors.red)),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                  onPressed: _removeTrack,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSliders() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          // Start Offset
          Row(
            children: [
              const Icon(Icons.skip_next, color: AppColors.textSecondary, size: 18),
              const SizedBox(width: 8),
              const Text('Start Offset', style: TextStyle(color: AppColors.textPrimary, fontSize: 13)),
              const Spacer(),
              Text('${_offset.toStringAsFixed(1)}s', style: const TextStyle(color: AppColors.textTertiary, fontSize: 12)),
            ],
          ),
          Slider(
            value: _offset,
            min: 0,
            max: 60,
            divisions: 120,
            activeColor: AppTheme.accentGold,
            inactiveColor: AppColors.divider,
            onChanged: (v) => setState(() => _offset = v),
          ),
          const Text('Skip silence at the beginning of the track',
              style: TextStyle(color: AppColors.textTertiary, fontSize: 11)),
          const SizedBox(height: 16),
          // Intro Duration
          Row(
            children: [
              const Icon(Icons.music_note, color: AppColors.textSecondary, size: 18),
              const SizedBox(width: 8),
              const Text('Pre-music Intro', style: TextStyle(color: AppColors.textPrimary, fontSize: 13)),
              const Spacer(),
              Text('${_intro.toStringAsFixed(1)}s', style: const TextStyle(color: AppColors.textTertiary, fontSize: 12)),
            ],
          ),
          Slider(
            value: _intro,
            min: 0,
            max: 60,
            divisions: 120,
            activeColor: AppColors.accent,
            inactiveColor: AppColors.divider,
            onChanged: (v) => setState(() => _intro = v),
          ),
          const Text('Duration of musical intro before the main song starts',
              style: TextStyle(color: AppColors.textTertiary, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildPreviewControls() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Text('PREVIEW', style: TextStyle(color: AppColors.textTertiary, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              const Spacer(),
              Text(
                '${_formatTime(_position)} / ${_formatTime(_duration)}',
                style: const TextStyle(color: AppColors.textTertiary, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: _duration.inMilliseconds > 0 ? _position.inMilliseconds / _duration.inMilliseconds : 0,
            backgroundColor: AppColors.divider,
            valueColor: AlwaysStoppedAnimation<Color>(
              _isPreviewing ? AppTheme.accentGold : AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: Icon(
                  _isPreviewing ? Icons.stop : Icons.play_arrow,
                  color: AppColors.textPrimary,
                  size: 32,
                ),
                onPressed: _togglePreview,
              ),
              const SizedBox(width: 16),
              const Text('Play with current offset',
                  style: TextStyle(color: AppColors.textTertiary, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionMap(List<SectionData> sections) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text('SECTION TIMESTAMPS',
                  style: TextStyle(color: AppColors.textTertiary, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              Spacer(),
              Icon(Icons.info_outline, color: AppColors.textTertiary, size: 14),
            ],
          ),
          const SizedBox(height: 4),
          const Text('Play the track and tap Mark as each section begins',
              style: TextStyle(color: AppColors.textTertiary, fontSize: 11)),
          const SizedBox(height: 12),
          ...sections.asMap().entries.map((entry) {
            final i = entry.key;
            final section = entry.value;
            final ts = _getTimestampForSection(i);
            final isMarked = ts != null;

            return Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.divider, width: 0.5),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isMarked ? Colors.green.withValues(alpha: 0.2) : AppColors.divider,
                    ),
                    child: Center(
                      child: Icon(
                        isMarked ? Icons.check : Icons.circle_outlined,
                        size: 14,
                        color: isMarked ? Colors.green : AppColors.textTertiary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      section.name.isNotEmpty ? section.name : 'Section ${i + 1}',
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                    ),
                  ),
                  if (isMarked)
                    GestureDetector(
                      onTap: () => _editTimestamp(i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.divider,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          _formatTime(Duration(milliseconds: (ts * 1000).round())),
                          style: const TextStyle(color: AppTheme.accentGold, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 28,
                    child: TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        backgroundColor: _isPreviewing ? AppColors.accentMuted : AppColors.divider,
                        foregroundColor: _isPreviewing ? AppColors.accent : AppColors.textTertiary,
                      ),
                      onPressed: _isPreviewing ? () => _markSection(i) : null,
                      child: Text(
                        isMarked ? 'Re-mark' : 'Mark',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 8),
          if (_timestamps.isNotEmpty)
            TextButton(
              onPressed: _clearTimestamps,
              child: const Text('Clear all timestamps', style: TextStyle(color: Colors.red, fontSize: 12)),
            ),
        ],
      ),
    );
  }

  void _clearTimestamps() {
    setState(() => _timestamps.clear());
  }

  void _editTimestamp(int sectionIndex) {
    final sectionId = _getSectionId(sectionIndex);
    if (sectionId == null) return;
    final current = _getTimestampForSection(sectionIndex);
    final controller = TextEditingController(
      text: current != null ? current.toStringAsFixed(1) : '0.0',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          'Edit timestamp: ${_getSectionName(sectionIndex) ?? 'Section ${sectionIndex + 1}'}',
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
        ),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: const InputDecoration(
            labelText: 'Seconds',
            labelStyle: TextStyle(color: AppColors.textTertiary),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.divider)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textTertiary)),
          ),
          TextButton(
            onPressed: () {
              final val = double.tryParse(controller.text);
              if (val != null) {
                final existing = _timestamps.indexWhere((t) => t.sectionId == sectionId);
                if (existing >= 0) {
                  _timestamps[existing].timestamp = val;
                } else {
                  _timestamps.add(SectionTimestamp(sectionId: sectionId, timestamp: val));
                }
                setState(() {});
              }
              Navigator.pop(ctx);
            },
            child: const Text('Set', style: TextStyle(color: AppTheme.accentGold)),
          ),
        ],
      ),
    );
  }
}

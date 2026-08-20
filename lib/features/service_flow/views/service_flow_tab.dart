import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/service_flow_provider.dart';
import '../../../core/widgets/skeleton_loader.dart';


class ServiceFlowTab extends ConsumerWidget {
  const ServiceFlowTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flowsAsync = ref.watch(serviceFlowsProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: flowsAsync.when(
            loading: () => Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonLoader(width: 160, height: 14),
                  const SizedBox(height: 8),
                  SkeletonLoader(width: 280, height: 10),
                  const SizedBox(height: 16),
                  ...List.generate(4, (_) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SkeletonLoader(width: 140, height: 14),
                          const SizedBox(height: 8),
                          SkeletonLoader(width: 200, height: 10),
                        ],
                      ),
                    ),
                  )),
                ],
              ),
            ),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (flows) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("SERVICE FLOWS",
                    style: TextStyle(color: AppTheme.textTertiary, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                const SizedBox(height: 4),
                const Text("Plan your full service order with songs, sermon, and readings.",
                    style: TextStyle(color: AppTheme.textTertiary, fontSize: 13)),
                const SizedBox(height: 16),
                Expanded(
                  child: flows.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.calendar_month, size: 48, color: AppColors.textTertiary),
                              const SizedBox(height: 16),
                              const Text("No service flows yet",
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              ElevatedButton(
                                onPressed: () => _createFlow(context, ref),
                                child: const Text('Create first service'),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: flows.length,
                          itemBuilder: (context, i) => _buildFlowCard(context, ref, flows[i]),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.accentGold,
        foregroundColor: const Color(0xFF1A1200),
        onPressed: () => _createFlow(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFlowCard(BuildContext context, WidgetRef ref, ServiceFlow flow) {
    return Card(
      color: AppTheme.darkCard,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        title: Text(flow.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${flow.date} · ${flow.notes ?? ""}', style: const TextStyle(color: AppTheme.textTertiary, fontSize: 12)),
        trailing: IconButton(
          icon: const Icon(Icons.edit, color: Colors.grey, size: 20),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ServiceFlowEditorView(flow)),
          ),
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ServiceFlowEditorView(flow)),
        ),
      ),
    );
  }

  Future<void> _createFlow(BuildContext context, WidgetRef ref) async {
    final nameCtl = TextEditingController();
    final dateCtl = TextEditingController(text: DateTime.now().toIso8601String().split('T').first);
    final notesCtl = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Service Flow'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtl, decoration: const InputDecoration(labelText: 'Service name', hintText: 'e.g. Sunday Morning')),
            const SizedBox(height: 8),
            TextField(controller: dateCtl, decoration: const InputDecoration(labelText: 'Date')),
            const SizedBox(height: 8),
            TextField(controller: notesCtl, decoration: const InputDecoration(labelText: 'Notes (optional)'), maxLines: 2),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => nameCtl.text.trim().isNotEmpty ? Navigator.pop(ctx, true) : null,
            child: const Text('Create', style: TextStyle(color: AppTheme.accentGold)),
          ),
        ],
      ),
    );

    if (result == true && context.mounted) {
      await ref.read(serviceFlowDaoProvider).createFlow(
        nameCtl.text.trim(),
        dateCtl.text.trim(),
        notes: notesCtl.text.trim().isEmpty ? null : notesCtl.text.trim(),
      );
    }
  }
}

class ServiceFlowEditorView extends ConsumerStatefulWidget {
  final ServiceFlow flow;
  const ServiceFlowEditorView(this.flow, {super.key});

  @override
  ConsumerState<ServiceFlowEditorView> createState() => _ServiceFlowEditorViewState();
}

class _ServiceFlowEditorViewState extends ConsumerState<ServiceFlowEditorView> {
  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(serviceFlowItemsProvider(widget.flow.id));
    final songsAsync = ref.watch(songsDaoProvider).getAllSongs();

    return Scaffold(
      appBar: AppBar(title: Text(widget.flow.name)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(widget.flow.date, style: const TextStyle(color: AppTheme.textTertiary)),
          ),
          Expanded(
            child: itemsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (items) {
                if (items.isEmpty) {
                  return const Center(child: Text('No items yet. Tap + to add.', style: TextStyle(color: AppTheme.textTertiary)));
                }
                return ReorderableListView.builder(
                  itemCount: items.length,
                  onReorder: (oldIdx, newIdx) {
                    final updated = List<ServiceFlowItem>.from(items);
                    final item = updated.removeAt(oldIdx);
                    updated.insert(newIdx, item);
                    ref.read(serviceFlowDaoProvider).updateItemOrder(
                      widget.flow.id,
                      updated.map((i) => i.id).toList(),
                    );
                  },
                  itemBuilder: (context, i) {
                    final item = items[i];
                    return Card(
                      key: ValueKey(item.id),
                      color: AppTheme.darkCard,
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: _itemIcon(item.type),
                        title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        subtitle: Row(
                          children: [
                            _typeChip(item.type),
                            if (item.durationMinutes != null) ...[
                              const SizedBox(width: 8),
                              Text('${item.durationMinutes}min', style: TextStyle(color: AppTheme.textTertiary, fontSize: 11)),
                            ],
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.close, size: 18, color: Colors.red),
                          onPressed: () => ref.read(serviceFlowDaoProvider).removeItem(item.id),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.accentGold,
        foregroundColor: const Color(0xFF1A1200),
        onPressed: () => _addItem(context, ref, songsAsync),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _typeChip(String type) {
    final colors = {
      'song': AppTheme.accentGold,
      'sermon': AppColors.accent,
      'scripture': Colors.green,
      'prayer': AppColors.accent,
      'announcement': Colors.orange,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: (colors[type] ?? Colors.grey).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(type.toUpperCase(), style: TextStyle(fontSize: 9, color: colors[type] ?? Colors.grey, fontWeight: FontWeight.bold)),
    );
  }

  Widget _itemIcon(String type) {
    final icons = {
      'song': Icons.music_note,
      'sermon': Icons.church,
      'scripture': Icons.menu_book,
      'prayer': Icons.handshake,
      'announcement': Icons.campaign,
    };
    return Icon(icons[type] ?? Icons.circle, color: Colors.grey, size: 20);
  }

  Future<void> _addItem(BuildContext context, WidgetRef ref, Future<List<Song>> songsFuture) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => _AddItemDialog(songsFuture: songsFuture),
    );

    if (result == null || !context.mounted) return;

    await ref.read(serviceFlowDaoProvider).addItem(
      widget.flow.id,
      result['type'] as String,
      result['title'] as String,
      songId: result['songId'] as int?,
      durationMinutes: result['durationMinutes'] as int?,
      notes: result['notes'] as String?,
      scriptureRef: result['scriptureRef'] as String?,
    );
  }
}

class _AddItemDialog extends StatefulWidget {
  final Future<List<Song>> songsFuture;
  const _AddItemDialog({required this.songsFuture});

  @override
  State<_AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<_AddItemDialog> {
  String _type = 'song';
  final _titleCtl = TextEditingController();
  final _durationCtl = TextEditingController();
  final _notesCtl = TextEditingController();
  final _scriptureCtl = TextEditingController();
  int? _selectedSongId;

  final _types = ['song', 'sermon', 'scripture', 'prayer', 'announcement'];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Item'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Type', style: TextStyle(fontSize: 12, color: AppTheme.textTertiary)),
            const SizedBox(height: 4),
            DropdownButton<String>(
              value: _type,
              isExpanded: true,
              items: _types.map((t) => DropdownMenuItem(value: t, child: Text(t[0].toUpperCase() + t.substring(1)))).toList(),
              onChanged: (v) => setState(() => _type = v ?? 'song'),
            ),
            const SizedBox(height: 8),
            TextField(controller: _titleCtl, decoration: const InputDecoration(labelText: 'Title', hintText: 'e.g. Amazing Grace')),
            if (_type == 'scripture') ...[
              const SizedBox(height: 8),
              TextField(controller: _scriptureCtl, decoration: const InputDecoration(labelText: 'Scripture reference', hintText: 'e.g. Psalm 23')),
            ],
            if (_type == 'song') ...[
              const SizedBox(height: 8),
              FutureBuilder<List<Song>>(
                future: widget.songsFuture,
                builder: (context, snap) {
                  final songs = snap.data ?? [];
                  return DropdownButton<int>(
                    value: _selectedSongId,
                    isExpanded: true,
                    hint: const Text('Select song'),
                    items: songs.map((s) => DropdownMenuItem(value: s.id, child: Text(s.title))).toList(),
                    onChanged: (v) {
                      setState(() => _selectedSongId = v);
                      if (v != null) {
                        final song = songs.firstWhere((s) => s.id == v);
                        _titleCtl.text = song.title;
                      }
                    },
                  );
                },
              ),
            ],
            const SizedBox(height: 8),
            TextField(controller: _durationCtl, decoration: const InputDecoration(labelText: 'Duration (minutes)'), keyboardType: TextInputType.number),
            const SizedBox(height: 8),
            TextField(controller: _notesCtl, decoration: const InputDecoration(labelText: 'Notes'), maxLines: 2),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(
          onPressed: () {
            if (_titleCtl.text.trim().isEmpty) return;
            Navigator.pop(context, {
              'type': _type,
              'title': _titleCtl.text.trim(),
              'songId': _selectedSongId,
              'durationMinutes': int.tryParse(_durationCtl.text),
              'notes': _notesCtl.text.trim().isEmpty ? null : _notesCtl.text.trim(),
              'scriptureRef': _scriptureCtl.text.trim().isEmpty ? null : _scriptureCtl.text.trim(),
            });
          },
          child: const Text('Add', style: TextStyle(color: AppTheme.accentGold)),
        ),
      ],
    );
  }
}

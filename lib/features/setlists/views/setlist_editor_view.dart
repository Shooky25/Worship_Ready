import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/providers.dart';

class SetlistEditorView extends ConsumerStatefulWidget {
  final int? setlistId;

  const SetlistEditorView({super.key, this.setlistId});

  @override
  ConsumerState<SetlistEditorView> createState() => _SetlistEditorViewState();
}

class _SetlistEditorViewState extends ConsumerState<SetlistEditorView> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _name = '';
    if (widget.setlistId != null) _load();
  }

  Future<void> _load() async {
    final dao = ref.read(setlistsDaoProvider);
    final setlist = await dao.getSetlistById(widget.setlistId!);
    if (setlist != null && mounted) setState(() => _name = setlist.name);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final dao = ref.read(setlistsDaoProvider);
      if (widget.setlistId == null) {
        await dao.insertSetlist(SetlistsCompanion.insert(name: _name));
      } else {
        final existing = await dao.getSetlistById(widget.setlistId!);
        if (existing != null) {
          await dao.updateSetlist(existing.copyWith(name: _name));
        }
      }
      if (mounted) {
        ref.invalidate(setlistsProvider);
        Navigator.pop(context, true);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.setlistId == null ? 'New Setlist' : 'Edit Setlist')),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextFormField(
                initialValue: _name,
                decoration: const InputDecoration(labelText: 'Setlist name *'),
                validator: (v) => v == null || v.trim().isEmpty ? 'Name is required' : null,
                onChanged: (v) => _name = v,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.black,
                  ),
                  child: _isSaving
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

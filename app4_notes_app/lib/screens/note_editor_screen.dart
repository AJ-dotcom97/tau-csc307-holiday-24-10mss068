import 'package:flutter/material.dart';
import '../models/note.dart';

class NoteEditorResult {
  const NoteEditorResult({this.note, this.deleted = false});

  final Note? note;
  final bool deleted;
}

class NoteEditorScreen extends StatefulWidget {
  const NoteEditorScreen({super.key, this.existingNote});

  final Note? existingNote;

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  late bool _isPinned;
  late bool _isCompleted;

  bool get _isEditing => widget.existingNote != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingNote;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _bodyController = TextEditingController(text: existing?.body ?? '');
    _isPinned = existing?.isPinned ?? false;
    _isCompleted = existing?.isCompleted ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final now = DateTime.now();
    final existing = widget.existingNote;
    final note = Note(
      id: existing?.id ?? now.microsecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      body: _bodyController.text.trim(),
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
      isPinned: _isPinned,
      isCompleted: _isCompleted,
    );

    Navigator.of(context).pop(NoteEditorResult(note: note));
  }

  void _delete() {
    Navigator.of(context).pop(const NoteEditorResult(deleted: true));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Note' : 'New Note'),
        actions: [
          IconButton(
            tooltip: _isPinned ? 'Unpin' : 'Pin',
            icon: Icon(
              _isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
              color: _isPinned ? scheme.primary : null,
            ),
            onPressed: () => setState(() => _isPinned = !_isPinned),
          ),
          if (_isEditing)
            IconButton(
              tooltip: 'Delete note',
              icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
              onPressed: _delete,
            ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton(
              onPressed: _save,
              child: const Text('Save'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        hintText: 'Enter a title',
                      ),
                      validator: (value) {
                        if ((value == null || value.trim().isEmpty) &&
                            _bodyController.text.trim().isEmpty) {
                          return 'Add a title or note content';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _bodyController,
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 8,
                      maxLines: 16,
                      decoration: const InputDecoration(
                        labelText: 'Content',
                        hintText: 'Write your note or task details...',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Column(
                        children: [
                          SwitchListTile(
                            secondary: const Icon(Icons.push_pin_outlined),
                            title: const Text('Pin to top'),
                            value: _isPinned,
                            onChanged: (v) => setState(() => _isPinned = v),
                          ),
                          const Divider(height: 1),
                          SwitchListTile(
                            secondary: const Icon(Icons.check_circle_outline),
                            title: const Text('Mark as completed'),
                            value: _isCompleted,
                            onChanged: (v) => setState(() => _isCompleted = v),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

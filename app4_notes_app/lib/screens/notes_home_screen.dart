import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/notes_storage.dart';
import '../widgets/note_card.dart';
import 'note_editor_screen.dart';

enum _NoteFilter { all, pinned, active, completed }

class NotesHomeScreen extends StatefulWidget {
  const NotesHomeScreen({super.key, required this.storage});

  final NotesStorage storage;

  @override
  State<NotesHomeScreen> createState() => _NotesHomeScreenState();
}

class _NotesHomeScreenState extends State<NotesHomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Note> _notes = [];
  String _query = '';
  _NoteFilter _filter = _NoteFilter.all;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _query = _searchController.text.trim().toLowerCase();
      });
    });
    _loadNotes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    final loaded = await widget.storage.loadNotes();
    if (!mounted) return;
    setState(() {
      _notes = loaded;
      _isLoading = false;
    });
  }

  Future<void> _persist() async {
    await widget.storage.saveNotes(_notes);
  }

  List<Note> get _visibleNotes {
    final filtered = _notes.where((note) {
      final matchesFilter = switch (_filter) {
        _NoteFilter.all => true,
        _NoteFilter.pinned => note.isPinned,
        _NoteFilter.active => !note.isCompleted,
        _NoteFilter.completed => note.isCompleted,
      };
      if (!matchesFilter) return false;
      if (_query.isEmpty) return true;
      return note.title.toLowerCase().contains(_query) ||
          note.body.toLowerCase().contains(_query);
    }).toList();

    filtered.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      return b.updatedAt.compareTo(a.updatedAt);
    });

    return filtered;
  }

  Future<void> _openEditor({Note? note}) async {
    final result = await Navigator.of(context).push<NoteEditorResult>(
      MaterialPageRoute(
        builder: (_) => NoteEditorScreen(existingNote: note),
      ),
    );
    if (result == null) return;

    if (result.deleted && note != null) {
      await _deleteNote(note);
      return;
    }

    final saved = result.note;
    if (saved == null) return;

    setState(() {
      final index = _notes.indexWhere((n) => n.id == saved.id);
      if (index == -1) {
        _notes = [saved, ..._notes];
      } else {
        final updated = List<Note>.from(_notes);
        updated[index] = saved;
        _notes = updated;
      }
    });
    await _persist();
  }

  Future<void> _togglePin(Note note) async {
    setState(() {
      _notes = _notes
          .map(
            (n) => n.id == note.id
                ? n.copyWith(isPinned: !n.isPinned, updatedAt: DateTime.now())
                : n,
          )
          .toList();
    });
    await _persist();
  }

  Future<void> _toggleComplete(Note note) async {
    setState(() {
      _notes = _notes
          .map(
            (n) => n.id == note.id
                ? n.copyWith(
                    isCompleted: !n.isCompleted,
                    updatedAt: DateTime.now(),
                  )
                : n,
          )
          .toList();
    });
    await _persist();
  }

  Future<void> _deleteNote(Note note) async {
    final index = _notes.indexWhere((n) => n.id == note.id);
    if (index == -1) return;

    setState(() {
      _notes = List<Note>.from(_notes)..removeAt(index);
    });
    await _persist();

    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Note deleted'),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              setState(() {
                final restored = List<Note>.from(_notes);
                restored.insert(index.clamp(0, restored.length), note);
                _notes = restored;
              });
              await _persist();
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final visible = _visibleNotes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes & Tasks'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${_notes.length} saved',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New note'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                  child: TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search by title or content...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close_rounded),
                              onPressed: _searchController.clear,
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      _buildFilterChip('All', _NoteFilter.all),
                      const SizedBox(width: 8),
                      _buildFilterChip('Pinned', _NoteFilter.pinned),
                      const SizedBox(width: 8),
                      _buildFilterChip('Active', _NoteFilter.active),
                      const SizedBox(width: 8),
                      _buildFilterChip('Done', _NoteFilter.completed),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : visible.isEmpty
                          ? _EmptyState(
                              hasNotes: _notes.isNotEmpty,
                              onCreate: () => _openEditor(),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
                              itemCount: visible.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final note = visible[index];
                                return NoteCard(
                                  note: note,
                                  onTap: () => _openEditor(note: note),
                                  onTogglePin: () => _togglePin(note),
                                  onToggleComplete: () => _toggleComplete(note),
                                  onDelete: () => _deleteNote(note),
                                );
                              },
                            ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, _NoteFilter filter) {
    return ChoiceChip(
      label: Text(label),
      selected: _filter == filter,
      onSelected: (_) => setState(() => _filter = filter),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.hasNotes, required this.onCreate});

  final bool hasNotes;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasNotes ? Icons.search_off_rounded : Icons.note_alt_outlined,
              size: 56,
              color: scheme.onSurfaceVariant.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 12),
            Text(
              hasNotes ? 'No matching notes' : 'No notes yet',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              hasNotes
                  ? 'Try a different keyword or filter.'
                  : 'Tap "New note" to save your first note offline.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (!hasNotes) ...[
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: onCreate,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Create note'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

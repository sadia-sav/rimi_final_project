import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _supabase = Supabase.instance.client;

  List<Map<String, dynamic>> notes = [];
  bool _loading = true;

  final _titleController = TextEditingController();
  final _contentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchNotes();

    // Real-time subscription for web
    _supabase
        .from('notes:user_id=eq.${_supabase.auth.currentUser!.id}')
        .stream(primaryKey: ['id'])
        .listen((_) {
      _fetchNotes(); // optional: still keep for any external changes
    });
  }

  // Fetch notes
  Future<void> _fetchNotes() async {
    setState(() => _loading = true);

    final result = await _supabase
        .from('notes')
        .select()
        .eq('user_id', _supabase.auth.currentUser!.id)
        .order('created_at', ascending: false);

    setState(() {
      notes = List<Map<String, dynamic>>.from(result);
      _loading = false;
    });
  }

  // Add new note
  Future<void> _addNote() async {
    if (_titleController.text.isEmpty) return;

    try {
      final response = await _supabase.from('notes').insert({
        'user_id': _supabase.auth.currentUser!.id,
        'title': _titleController.text,
        'content': _contentController.text,
      }).select().single();

      // Add immediately to UI
      setState(() {
        notes.insert(0, response);
      });

      _titleController.clear();
      _contentController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add note: $e')),
      );
    }
  }

  // Update note
  Future<void> _updateNote(Map<String, dynamic> note) async {
    _titleController.text = note['title'] ?? '';
    _contentController.text = note['content'] ?? '';

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Note'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: _contentController,
              decoration: const InputDecoration(labelText: 'Content'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                final updatedNote = await _supabase
                    .from('notes')
                    .update({
                      'title': _titleController.text,
                      'content': _contentController.text,
                    })
                    .eq('id', note['id'])
                    .select()
                    .single();

                setState(() {
                  final index = notes.indexWhere((n) => n['id'] == note['id']);
                  if (index != -1) notes[index] = updatedNote;
                });

                Navigator.pop(context);
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to update note: $e')),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // Delete note
  Future<void> _deleteNote(String id) async {
    try {
      await _supabase.from('notes').delete().eq('id', id);

      // Remove from UI immediately
      setState(() {
        notes.removeWhere((note) => note['id'] == id);
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete note: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Notes'),
        backgroundColor: Colors.blueAccent,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : notes.isEmpty
              ? const Center(child: Text('No notes yet!'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: notes.length,
                  itemBuilder: (_, index) {
                    final note = notes[index];
                    final color = Colors.primaries[index % Colors.primaries.length].shade100;

                    return Card(
                      color: color,
                      child: ListTile(
                        title: Text(
                          note['title'] ?? '',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(note['content'] ?? ''),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _updateNote(note),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteNote(note['id']),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _titleController.clear();
          _contentController.clear();
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Add Note'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: 'Title'),
                  ),
                  TextField(
                    controller: _contentController,
                    decoration: const InputDecoration(labelText: 'Content'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    _addNote();
                    Navigator.pop(context);
                  },
                  child: const Text('Add'),
                ),
              ],
            ),
          );
        },
        child: const Icon(Icons.add),
        backgroundColor: Colors.blueAccent,
      ),
    );
  }
}
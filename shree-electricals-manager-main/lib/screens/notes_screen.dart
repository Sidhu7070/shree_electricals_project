import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:estimation/models/note_model.dart';
import 'package:estimation/utils/color_theme.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _showAddNoteDialog([AppNote? note]) {
    if (note != null) {
      _titleController.text = note.title;
      _contentController.text = note.content;
    } else {
      _titleController.clear();
      _contentController.clear();
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          note == null ? "New Note" : "Edit Note",
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _contentController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: "Site Details / Notes",
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: appAmber),
            onPressed: () {
              final title = _titleController.text.trim();
              final content = _contentController.text.trim();
              if (title.isEmpty && content.isEmpty) {
                Navigator.pop(ctx);
                return;
              }

              final box = Hive.box<AppNote>('app_notes');
              if (note == null) {
                box.add(AppNote(
                  title: title.isEmpty ? "Untitled Note" : title,
                  content: content,
                  createdAt: DateTime.now(),
                ));
              } else {
                note.title = title.isEmpty ? "Untitled Note" : title;
                note.content = content;
                note.save();
              }
              Navigator.pop(ctx);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return "$d/$m/${dt.year}";
  }

  @override
  Widget build(BuildContext context) {
    final notesBox = Hive.box<AppNote>('app_notes');

    return Scaffold(
      backgroundColor: appBackground,
      appBar: AppBar(title: const Text("Quick Notes")),
      body: ValueListenableBuilder(
        valueListenable: notesBox.listenable(),
        builder: (context, Box<AppNote> box, _) {
          if (box.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.note_alt_outlined, size: 48, color: appTextSecondary),
                  SizedBox(height: 12),
                  Text(
                    "No quick notes yet",
                    style: TextStyle(
                      color: appTextPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "Tap + New Note to save site details.",
                    style: TextStyle(color: appTextSecondary, fontSize: 13),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
            itemCount: box.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final note = box.getAt(index)!;
              return Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _showAddNoteDialog(note),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: appAmber.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.sticky_note_2_outlined, color: appAmber, size: 22),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                note.title,
                                style: const TextStyle(
                                  color: appTextPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              if (note.content.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  note.content,
                                  style: const TextStyle(
                                    color: appTextSecondary,
                                    fontSize: 13,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                              const SizedBox(height: 6),
                              Text(
                                _formatDate(note.createdAt),
                                style: const TextStyle(
                                  color: appTextSecondary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: "Delete Note",
                          icon: const Icon(Icons.delete_outline_rounded, color: appRed, size: 21),
                          onPressed: () => box.deleteAt(index),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: appAmber,
        foregroundColor: Colors.white,
        onPressed: () => _showAddNoteDialog(),
        icon: const Icon(Icons.add_rounded),
        label: const Text("New Note", style: TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/note_response.dart';
import '../../core/services/note_service.dart';

class AddNotePage extends StatefulWidget {
  final NoteResponse? existingNote;

  const AddNotePage({super.key, this.existingNote});

  @override
  State<AddNotePage> createState() => _AddNotePageState();
}

class _AddNotePageState extends State<AddNotePage> {
  final titleController = TextEditingController();
  final contentController = TextEditingController();
  final tagsController = TextEditingController();
  final NoteService _noteService = NoteService();

  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    if (widget.existingNote != null) {
      titleController.text = widget.existingNote!.title;
      contentController.text = widget.existingNote!.contentMd;
      tagsController.text = widget.existingNote!.tags.join(', ');
    }
  }

 Future<void> _saveNote() async {
  final title = titleController.text.trim();
  final content = contentController.text.trim();
  final tags = tagsController.text
      .split(',')
      .map((t) => t.trim())
      .where((t) => t.isNotEmpty)
      .toSet();

  if (title.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Title is required.")),
    );
    return;
  }

  if (title.length < 3) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Title must be at least 3 characters.")),
    );
    return;
  }

  if (content.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Content cannot be empty.")),
    );
    return;
  }

  if (content.length > 50000) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Content must not exceed 50,000 characters.")),
    );
    return;
  }


  setState(() => isLoading = true);
  bool wasUpdated = false;

  try {
    if (widget.existingNote == null) {
      // CREATE NEW NOTE
      final newNote = await _noteService.createNote(
        title: title,
        contentMd: content,
        tags: tags,
      );

      wasUpdated = true;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Note '${newNote.title}' created!")),
      );
    } else {
      // UPDATE NOTE
      final updatedNote = await _noteService.updateNote(
        id: widget.existingNote!.id,
        title: title,
        contentMd: content,
        tags: tags,
      );

      wasUpdated = true;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Note '${updatedNote.title}' updated!")),
      );
    }

    Navigator.pop(context, wasUpdated);

  } catch (e) {

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Error: $e")),
    );

  } finally {
    setState(() => isLoading = false);
  }
}


  InputDecoration _inputStyle(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Theme.of(context).colorScheme.primary),
      labelStyle: GoogleFonts.poppins(fontSize: 15, color: Colors.grey[700]),
      enabledBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: Colors.grey),
      ),
      focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(
          color: Colors.blue,
          width: 2,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingNote != null;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(
          isEditing ? "Edit Note" : "Add Note",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back,
              color: Theme.of(context).colorScheme.primary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: titleController,
                decoration: _inputStyle("Title *", Icons.title_outlined),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: tagsController,
                decoration:
                    _inputStyle("Tags (comma separated)", Icons.tag_outlined),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: TextField(
                  controller: contentController,
                  maxLines: null,
                  expands: true,
                  decoration: _inputStyle("Content", Icons.notes_outlined)
                      .copyWith(alignLabelWithHint: true),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: isLoading ? null : _saveNote,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child:
                              CircularProgressIndicator(color: Colors.white))
                      : const Icon(Icons.save_outlined, color: Colors.white),
                  label: Text(
                    isLoading
                        ? "Saving..."
                        : (isEditing ? "Update Note" : "Save Note"),
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
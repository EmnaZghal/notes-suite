import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/note_response.dart';
import '../../core/services/note_service.dart';

class PublicNoteDetailPage extends StatefulWidget {
  final String noteId;
  const PublicNoteDetailPage({super.key, required this.noteId});

  @override
  State<PublicNoteDetailPage> createState() => _PublicNoteDetailPageState();
}

class _PublicNoteDetailPageState extends State<PublicNoteDetailPage> {
  final NoteService _noteService = NoteService();
  NoteResponse? note;
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadNote();
  }

  Future<void> _loadNote() async {
    try {
      final fetched = await _noteService.fetchPublicNoteByToken(widget.noteId);
      setState(() {
        note = fetched;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Public Note")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(
              child: Text("$error", style: const TextStyle(color: Colors.red)),
            )
          : note == null
          ? const Center(child: Text("Note not found"))
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    note!.title,
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    note!.contentMd,
                    style: GoogleFonts.openSans(fontSize: 16),
                  ),
                  const Spacer(),
                  Text(
                    "Last updated: ${note!.updatedAt.day}/${note!.updatedAt.month}/${note!.updatedAt.year}",
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
    );
  }
}

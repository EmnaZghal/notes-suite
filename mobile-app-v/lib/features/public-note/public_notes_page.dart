import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/services/note_service.dart';
import '../../models/note_response.dart';

class PublicNotesPage extends StatefulWidget {
  const PublicNotesPage({super.key});

  @override
  State<PublicNotesPage> createState() => _PublicNotesPageState();
}

class _PublicNotesPageState extends State<PublicNotesPage> {
  final NoteService _noteService = NoteService();
  List<NoteResponse> notes = [];
  bool isLoading = true;
  String? error;
  String searchQuery = "";
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _fetchPublicNotes();
  }

  Future<void> _fetchPublicNotes() async {
    setState(() => isLoading = true);
    try {
      final fetched = await _noteService.fetchPublicNotes(query: searchQuery);
      setState(() {
        notes = fetched;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  void _onSearchChanged(String val) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      setState(() => searchQuery = val.trim());
      _fetchPublicNotes();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Public Notes"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: "Search public notes...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : error != null
                  ? Center(
                      child: Text(
                        "$error",
                        style: const TextStyle(color: Colors.red),
                      ),
                    )
                  : notes.isEmpty
                  ? const Center(child: Text("No public notes found"))
                  : ListView.builder(
                      itemCount: notes.length,
                      itemBuilder: (context, index) {
                        final note = notes[index];
                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                '/public-detail',
                                arguments: note.publicLink?.urlToken ?? '',
                              );
                            },
                            title: Text(
                              note.title,
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              note.contentMd,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

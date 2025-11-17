import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../../core/providers/note_provider.dart';
import '../../core/providers/connectivity_provider.dart';
import '../../models/note_response.dart';
import 'add_note_page.dart';
import 'share/share_dialog.dart';
import 'public/public_dialog.dart';

class NoteDetailPage extends ConsumerStatefulWidget {
  final String noteId;

  const NoteDetailPage({super.key, required this.noteId});

  @override
  ConsumerState<NoteDetailPage> createState() => _NoteDetailPageState();
}

class _NoteDetailPageState extends ConsumerState<NoteDetailPage> {
  bool _modified = false;

  Future<void> _openPublicLink(String token) async {
    final url = Uri.parse("http://192.168.1.12:8080/api/v1/p/$token");
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void _editNote(NoteResponse note) async {
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddNotePage(existingNote: note)),
    );

    if (updated == true) {
      _modified = true;
      ref.invalidate(singleNoteProvider(widget.noteId));
    }
  }

  void _shareNote(NoteResponse note) async {
    final changed = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.8,
        child: ShareDialog(noteId: note.id),
      ),
    );

    if (changed == true) {
      _modified = true;
      ref.invalidate(singleNoteProvider(widget.noteId));
    }
  }

  void _makePublic(NoteResponse note) async {
    final changed = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.7,
        child: PublicDialog(noteId: note.id),
      ),
    );

    if (changed == true) {
      _modified = true;
      ref.invalidate(singleNoteProvider(widget.noteId));
    }
  }

  Future<void> _deleteNote(NoteResponse note) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Note"),
        content: const Text("Are you sure you want to delete this note?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await ref.read(noteServiceProvider).deleteNote(note.id);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final noteAsync = ref.watch(singleNoteProvider(widget.noteId));

    final connectivity = ref.watch(connectivityProvider);

    final conn = connectivity.asData?.value;
    final isOnline = conn != null && conn != ConnectivityResult.none;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Note Details",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Theme.of(context).colorScheme.primary,
          ),
          onPressed: () => Navigator.pop(context, _modified),
        ),
      ),
      body: noteAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("Error: $e")),
        data: (note) => _buildNoteContent(note, isOnline),
      ),
    );
  }

  Widget _buildNoteContent(NoteResponse note, bool isOnline) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  note.title,
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              if (note.canManage) ...[
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _editNote(note),
                ),

                if (isOnline) ...[
                  IconButton(
                    icon: const Icon(Icons.share_outlined),
                    onPressed: isOnline ? () => _shareNote(note) : null,
                  ),
                  IconButton(
                    icon: const Icon(Icons.public),
                    onPressed: isOnline ? () => _makePublic(note) : null,
                  ),
                ],
              ],
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Icon(
                note.visibility == "PUBLIC"
                    ? Icons.public
                    : note.visibility == "SHARED"
                    ? Icons.group
                    : Icons.lock,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(note.visibility),
            ],
          ),

          const SizedBox(height: 20),

          if (note.tags.isNotEmpty)
            Wrap(
              spacing: 8,
              children: note.tags.map((t) => Chip(label: Text(t))).toList(),
            ),

          if (note.visibility == "PUBLIC" && note.publicLink != null) ...[
            const SizedBox(height: 20),
            Row(
              children: [
                const Icon(Icons.link, color: Colors.blueAccent),
                const SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    onTap: () => _openPublicLink(note.publicLink!.urlToken),
                    child: Text(
                      note.publicLink!.urlToken,
                      style: const TextStyle(
                        decoration: TextDecoration.underline,
                        color: Colors.blueAccent,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.copy),
                  onPressed: () => Clipboard.setData(
                    ClipboardData(text: note.publicLink!.urlToken),
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 20),

          Text(
            note.contentMd,
            style: GoogleFonts.openSans(fontSize: 16, height: 1.5),
          ),

          const SizedBox(height: 24),

          Text(
            "Last updated: ${note.updatedAt.day}/${note.updatedAt.month}/${note.updatedAt.year}",
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}

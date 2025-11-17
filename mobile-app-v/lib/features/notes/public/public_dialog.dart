import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/note_service.dart';
import '../../../core/providers/note_provider.dart';
import '../../notification/top_toast.dart';

class PublicDialog extends ConsumerStatefulWidget {
  final String noteId;

  const PublicDialog({
    super.key,
    required this.noteId,
  });

  @override
  ConsumerState<PublicDialog> createState() => _PublicDialogState();
}

class _PublicDialogState extends ConsumerState<PublicDialog> {
  final NoteService _service = NoteService();

  bool loading = true;
  String? token;
  String? linkId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final note = await _service.fetchNoteById(widget.noteId);

      if (note.publicLink != null) {
        token = note.publicLink!.urlToken;
        linkId = note.publicLink!.id;
      }

      setState(() => loading = false);
    } catch (_) {
      loading = false;
      TopToast.show(context, "Error loading link", isError: true);
    }
  }

  Future<void> _create() async {
    loading = true;
    setState(() {});

    try {
      await _service.createPublicLink(widget.noteId);

      ref.invalidate(singleNoteProvider(widget.noteId));

      TopToast.show(context, "Public link created!");
      Navigator.pop(context, true);
    } catch (_) {
      loading = false;
      TopToast.show(context, "Error", isError: true);
    }
  }

  Future<void> _delete() async {
    if (linkId == null) return;

    loading = true;
    setState(() {});

    try {
      await _service.deletePublicLink(linkId!);

      ref.invalidate(singleNoteProvider(widget.noteId));

      TopToast.show(context, "Deleted");
      Navigator.pop(context, true);
    } catch (_) {
      loading = false;
      TopToast.show(context, "Error", isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fullUrl = token != null ? "https://notesapp.com/p/$token" : "";

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 50,
                    height: 5,
                    margin: const EdgeInsets.only(bottom: 15),
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),

                Text("Public Link",
                    style: GoogleFonts.poppins(
                        fontSize: 20, fontWeight: FontWeight.w600)),
                const SizedBox(height: 20),

                if (token == null) ...[
                  const Text("This note is not public yet."),
                  const SizedBox(height: 15),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.public),
                    label: const Text("Generate link"),
                    onPressed: _create,
                  ),
                ] else ...[
                  const Text("Your public link:"),
                  const SizedBox(height: 8),

                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SelectableText(fullUrl),
                  ),

                  const SizedBox(height: 15),

                  Row(
                    children: [
                      ElevatedButton.icon(
                        icon: const Icon(Icons.copy),
                        label: const Text("Copy"),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: fullUrl));
                          TopToast.show(context, "Copied!");
                        },
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.delete),
                        label: const Text("Delete"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        onPressed: _delete,
                      ),
                    ],
                  )
                ]
              ],
            ),
    );
  }
}

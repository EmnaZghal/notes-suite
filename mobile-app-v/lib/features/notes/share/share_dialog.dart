import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/note_service.dart';
import '../../../core/providers/note_provider.dart';
import '../../notification/top_toast.dart';

class ShareDialog extends ConsumerStatefulWidget {
  final String noteId;

  const ShareDialog({super.key, required this.noteId});

  @override
  ConsumerState<ShareDialog> createState() => _ShareDialogState();
}

class _ShareDialogState extends ConsumerState<ShareDialog> {
  final TextEditingController _emailController = TextEditingController();
  final NoteService _service = NoteService();

  List<Map<String, dynamic>> shares = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadShares();
  }

  Future<void> _loadShares() async {
    try {
      final data = await _service.fetchSharesForNote(widget.noteId);

      setState(() {
        shares = data;
        isLoading = false;
      });
    } catch (_) {
      isLoading = false;
      TopToast.show(context, "Error loading shares", isError: true);
    }
  }

  Future<void> _shareUser() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      TopToast.show(context, "Enter email", isError: true);
      return;
    }

    try {
      await _service.shareNoteWithUser(noteId: widget.noteId, email: email);

      ref.invalidate(singleNoteProvider(widget.noteId));

      TopToast.show(context, "Shared!");
      Navigator.pop(context, true);
    } on DioException catch (e) {
      TopToast.show(
        context,
        e.response?.data?["error"] ?? "Unknown error",
        isError: true,
      );
    }
  }

  Future<void> _deleteShare(String shareId) async {
    try {
      await _service.deleteShare(shareId);

      ref.invalidate(singleNoteProvider(widget.noteId));

      TopToast.show(context, "Share removed");
      Navigator.pop(context, true);
    } catch (_) {
      TopToast.show(context, "Error deleting", isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: isLoading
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

                  Text(
                    "Share",
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 15),

                  TextField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: "Email",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 10),
                  Center(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.share),
                      label: const Text("Share"),
                      onPressed: _shareUser,
                    ),
                  ),

                  const Divider(height: 25),

                  Text(
                    "Shared with:",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),

                  shares.isEmpty
                      ? const Text("No users.")
                      : Column(
                          children: shares
                              .map(
                                (s) => ListTile(
                                  leading: const Icon(Icons.person_outline),
                                  title: Text(s["email"] ?? "Unknown"),
                                  trailing: IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: s["id"] == null
                                        ? null
                                        : () => _deleteShare(s["id"]),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                ],
              ),
      ),
    );
  }
}

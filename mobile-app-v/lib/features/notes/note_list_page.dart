import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../../core/providers/note_provider.dart';
import '../../core/providers/connectivity_provider.dart';
import '../../widgets/note_menu_drawer.dart';
import '../../core/offline/sync_service.dart';
import '../../core/services/note_service.dart';

class NoteListPage extends ConsumerStatefulWidget {
  const NoteListPage({super.key});

  @override
  ConsumerState<NoteListPage> createState() => _NoteListPageState();
}

class _NoteListPageState extends ConsumerState<NoteListPage> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  String searchQuery = "";
  String selectedFilter = "All";
  Timer? _debounce;

  void _onSearchChanged(String val) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      setState(() => searchQuery = val.trim());
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _logout(BuildContext context) async {
    const storage = FlutterSecureStorage();
    await storage.delete(key: 'jwt_token');

    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(connectivityProvider, (previous, next) {
      final status = next.asData?.value;
      if (status != null && status != ConnectivityResult.none) {
        SyncService.instance.sync();
      }
    });
    final params = NoteFilterParams(
      query: searchQuery.isEmpty ? null : searchQuery,
      visibility: selectedFilter == "All" ? null : selectedFilter.toUpperCase(),
    );

    final notesAsync = ref.watch(notesFilteredProvider(params));

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        centerTitle: true,
        title: Text(
          "My Notes",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 22),
        ),
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        actions: [
          Consumer(
            builder: (context, ref, _) {
              final connectivity = ref.watch(connectivityProvider);

              return connectivity.when(
                data: (status) {
                  final isOnline = status != ConnectivityResult.none;
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Icon(
                      isOnline ? Icons.wifi : Icons.wifi_off,
                      color: isOnline ? Colors.green : Colors.red,
                      size: 26,
                    ),
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: Icon(Icons.sync, color: Colors.grey),
                ),
                error: (_, __) => const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: Icon(Icons.error, color: Colors.red),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),

      drawer: NoteMenuDrawer(
        onGoInternal: () {
          setState(() {
            selectedFilter = "All";
            searchQuery = "";
          });
        },
        onGoPublic: () {
          Navigator.pop(context);
          Navigator.pushNamed(context, '/public-notes');
        },
        onGoShared: () {
          setState(() {
            selectedFilter = "Shared";
            searchQuery = "";
          });
        },
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).colorScheme.primary,
        onPressed: () async {
          final created = await Navigator.pushNamed(context, '/notes/add');
          if (created == true) {
            ref.invalidate(
              notesFilteredProvider(
                NoteFilterParams(
                  query: searchQuery.isEmpty ? null : searchQuery,
                  visibility: selectedFilter == "All"
                      ? null
                      : selectedFilter.toUpperCase(),
                ),
              ),
            );
          }
        },
        child: const Icon(Icons.add, size: 28),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: "Search notes by title...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: _onSearchChanged,
            ),
            const SizedBox(height: 12),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ["All", "Private", "Shared", "Public"]
                    .map(
                      (filter) => Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(filter),
                          selected: selectedFilter == filter,
                          onSelected: (_) =>
                              setState(() => selectedFilter = filter),
                          selectedColor: Theme.of(context).colorScheme.primary,
                          labelStyle: TextStyle(
                            color: selectedFilter == filter
                                ? Colors.white
                                : Colors.black87,
                          ),
                          backgroundColor: Colors.grey.shade200,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 16),

            Expanded(
              child: notesAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                error: (err, _) => Center(
                  child: Text(
                    "Error loading notes: $err",
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
                data: (notes) {
                  if (notes.isEmpty) {
                    return const Center(child: Text("No notes found"));
                  }

                  return ListView.builder(
                    itemCount: notes.length,
                    itemBuilder: (context, index) {
                      final note = notes[index];

                      return Card(
                        elevation: 1,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(14),
                          onTap: () async {
                            final changed = await Navigator.pushNamed(
                              context,
                              '/notes/detail',
                              arguments: note.id,
                            );

                            if (changed == true) {
                              // ré-invalide avec les paramètres courants
                              ref.invalidate(
                                notesFilteredProvider(
                                  NoteFilterParams(
                                    query: searchQuery.isEmpty ? null : searchQuery,
                                    visibility: selectedFilter == "All"
                                        ? null
                                        : selectedFilter.toUpperCase(),
                                  ),
                                ),
                              );
                            }
                          },
                          title: Text(
                            note.title,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              note.contentMd,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[700],
                              ),
                            ),
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                note.visibility == "PUBLIC"
                                    ? Icons.public
                                    : note.visibility == "SHARED"
                                    ? Icons.group
                                    : Icons.lock,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "${note.updatedAt.day}/${note.updatedAt.month}",
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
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

extension CapExt on String {
  String capitalize() {
    if (isEmpty) return this;
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}

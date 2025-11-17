import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../services/note_service.dart';
import 'note_local_db.dart';
import 'offline_queue_db.dart';

class SyncService {
  static final SyncService instance = SyncService._internal();
  SyncService._internal();

  final NoteLocalDB _localDB = NoteLocalDB.instance;
  final OfflineQueueDB _queueDB = OfflineQueueDB.instance;
  final NoteService _noteService = NoteService();


  Future<bool> _isOnline() async {
    final conn = await Connectivity().checkConnectivity();
    return conn != ConnectivityResult.none;
  }


  Future<void> sync() async {
    final online = await _isOnline();
    if (!online) {
      print("Sync ignorée → pas d'Internet");
      return;
    }

    print("Démarrage synchronisation offline → API");

    final ops = await _queueDB.getOperations();
    if (ops.isEmpty) {
      print("Aucun élément à synchroniser");
      return;
    }

    for (final op in ops) {
      final int opId = op['id'] as int;
      final String noteId = op['note_id'] as String;
      final String operation = op['operation'] as String;
      final Map<String, dynamic> payload = jsonDecode(op['payload']);

      try {
        print("Sync opération: $operation pour note $noteId");

        if (operation == "CREATE") {
          await _syncCreate(payload, opId);
        } else if (operation == "UPDATE") {
          await _syncUpdate(noteId, payload, opId);
        } else if (operation == "DELETE") {
          await _syncDelete(noteId, opId);
        }
      } catch (e) {
        print("Erreur sync ($operation - $noteId): $e");
     
      }
    }

    print(" Sync terminée !");
  }


  Future<void> _syncCreate(Map<String, dynamic> payload, int opId) async {
  final note = await _noteService.createNoteOnline(
    title: payload['title'],
    contentMd: payload['contentMd'],
    tags: (payload['tags'] as List).map((e) => e.toString()).toSet(),
  );

  await _localDB.upsertNote(note, isDirty: false);

  await _queueDB.clearOperation(opId);

  print("CREATE synchronisée");
}

  Future<void> _syncUpdate(
      String noteId, Map<String, dynamic> payload, int opId) async {
    final updated = await _noteService.updateNoteOnline(
  id: noteId,
  title: payload['title'],
  contentMd: payload['contentMd'],
  tags: (payload['tags'] as List).map((e) => e.toString()).toSet(),
);


    await _localDB.upsertNote(updated, isDirty: false);

    await _queueDB.clearOperation(opId);

    print("UPDATE synchronisée");
  }


  Future<void> _syncDelete(String noteId, int opId) async {
    await _noteService.deleteNote(noteId);

    await _localDB.deleteLocal(noteId);

    await _queueDB.clearOperation(opId);

    print("DELETE synchronisée");
  }


  
}

import 'dart:convert';
import 'database_helper.dart';

class OfflineQueueDB {
  static final OfflineQueueDB instance = OfflineQueueDB._internal();
  OfflineQueueDB._internal();

  Future<void> addOperation({
    required String noteId,
    required String operation,
    required Map<String, dynamic> payload,
  }) async {
    final db = await DatabaseHelper.instance.database;

    await db.insert('offline_ops', {
      'note_id': noteId,
      'operation': operation,
      'payload': jsonEncode(payload),
      'ts': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getOperations() async {
    final db = await DatabaseHelper.instance.database;
    return await db.query('offline_ops', orderBy: 'ts ASC');
  }

  Future<void> clearOperation(int id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('offline_ops', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearAll() async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('offline_ops');
  }
}

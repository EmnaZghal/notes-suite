import 'dart:convert';
import 'database_helper.dart';
import '../../models/note_response.dart';
import 'package:sqflite/sqflite.dart';

class NoteLocalDB {
  static final NoteLocalDB instance = NoteLocalDB._internal();
  NoteLocalDB._internal();


  Future<void> upsertNote(
    NoteResponse note, {
    bool isDirty = false,
    String status = 'SYNCED',
  }) async {
    final db = await DatabaseHelper.instance.database;

    await db.insert('notes_local', {
      'id': note.id,
      'title': note.title,
      'content_md': note.contentMd,
      'visibility': note.visibility,
      'tags': jsonEncode(note.tags.toList()),
      'updated_at': note.updatedAt.toIso8601String(),
      'public_link': note.publicLink != null
          ? jsonEncode(note.publicLink!.toJson())
          : null,
      'can_manage': note.canManage ? 1 : 0,
      'is_dirty': isDirty ? 1 : 0,
      'status': status,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }


  Future<List<NoteResponse>> getAllNotes() async {
    final db = await DatabaseHelper.instance.database;
    final rows = await db.query(
  'notes_local',
  orderBy: 'updated_at DESC',
);

    return rows.map((e) {
      return NoteResponse(
        id: e['id'] as String,
        title: e['title'] as String,
        contentMd: e['content_md'] as String,
        visibility: e['visibility'] as String,
        updatedAt: DateTime.parse(e['updated_at'] as String),
        tags: (jsonDecode(e['tags'] as String) as List)
            .map((x) => x.toString())
            .toSet(),
        publicLink: e['public_link'] != null
            ? PublicLinkResponse.fromJson(
                jsonDecode(e['public_link'] as String),
              )
            : null,
        canManage: (e['can_manage'] as int) == 1,
      );
    }).toList();
  }


  Future<NoteResponse?> getNoteById(String id) async {
    final db = await DatabaseHelper.instance.database;
    final rows = await db.query(
      'notes_local',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (rows.isEmpty) return null;

    final e = rows.first;

    return NoteResponse(
      id: e['id'] as String,
      title: e['title'] as String,
      contentMd: e['content_md'] as String,
      visibility: e['visibility'] as String,
      updatedAt: DateTime.parse(e['updated_at'] as String),
      tags: (jsonDecode(e['tags'] as String) as List)
          .map((x) => x.toString())
          .toSet(),
      publicLink: e['public_link'] != null
          ? PublicLinkResponse.fromJson(jsonDecode(e['public_link'] as String))
          : null,
      canManage: (e['can_manage'] as int) == 1,
    );
  }

  Future<void> deleteLocal(String id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('notes_local', where: 'id = ?', whereArgs: [id]);
  }



  Future<void> clearNotes() async {
  final db = await DatabaseHelper.instance.database;
  await db.delete('notes_local');
}

  

}

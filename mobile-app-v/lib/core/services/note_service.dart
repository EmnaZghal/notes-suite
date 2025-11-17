import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../api/api_client.dart';
import '../api/endpoints.dart';
import '../../models/note_response.dart';
import '../offline/note_local_db.dart';
import '../offline/offline_queue_db.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class NoteService {
  final Dio _dio = ApiClient().dio;
  final _storage = const FlutterSecureStorage();

  Future<bool> _isOnline() async {
    final connectivity = await Connectivity().checkConnectivity();
    if (connectivity == ConnectivityResult.none) {
      return false;
    }

    try {
      await _dio.get(
        Endpoints.baseUrl + "/ping",
        options: Options(
          sendTimeout: Duration(milliseconds: 800),
          receiveTimeout: Duration(milliseconds: 800),
        ),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<List<NoteResponse>> fetchNotes({
    String? query,
    String? visibility,
    int page = 0,
    int size = 10,
  }) async {
    final online = await _isOnline();
    final localDB = NoteLocalDB.instance;

    final notesLocal = await localDB.getAllNotes();

    if (!online) {
      return notesLocal.where((note) {
        final matchesQuery = query == null || query.isEmpty || note.title.toLowerCase().contains(query.toLowerCase());
        final matchesVisibility = visibility == null || visibility.isEmpty ? true : note.visibility == visibility;
        return matchesQuery && matchesVisibility;
      }).toList();
    }

    try {
      final token = await _storage.read(key: 'jwt_token');
      if (token == null) throw Exception('No JWT token found');

      final response = await _dio.get(
        Endpoints.notes,
        queryParameters: {
          'query': query ?? '',
          'visibility': visibility ?? '',
          'page': page,
          'size': size,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );

      final content = response.data['content'] as List?;
      if (content == null) return [];

      final serverNotes = content.map((e) => NoteResponse.fromJson(e)).toList();

      for (final serverNote in serverNotes) {
        final local = await localDB.getNoteById(serverNote.id);
        if (local != null) {
          if (local.updatedAt.isAfter(serverNote.updatedAt)) {
            continue;
          }
        }
        await localDB.upsertNote(serverNote);
      }

      final updatedLocal = await localDB.getAllNotes();

      return updatedLocal.where((note) {
        final matchesQuery = query == null || query.isEmpty || note.title.toLowerCase().contains(query.toLowerCase());
        final matchesVisibility = visibility == null || visibility.isEmpty ? true : note.visibility == visibility;
        return matchesQuery && matchesVisibility;
      }).toList();

    } catch (_) {
      return notesLocal.where((note) {
        final matchesQuery = query == null || query.isEmpty || note.title.toLowerCase().contains(query.toLowerCase());
        final matchesVisibility = visibility == null || visibility.isEmpty ? true : note.visibility == visibility;
        return matchesQuery && matchesVisibility;
      }).toList();
    }
  }

  Future<NoteResponse> createNote({
    required String title,
    required String contentMd,
    Set<String>? tags,
  }) async {
    final online = await _isOnline();
    final queue = OfflineQueueDB.instance;
    final localDB = NoteLocalDB.instance;

    final noteTemp = NoteResponse(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      contentMd: contentMd,
      visibility: "PRIVATE",
      tags: tags ?? {},
      updatedAt: DateTime.now(),
      canManage: true,
      publicLink: null,
    );

    if (!online) {
      await localDB.upsertNote(noteTemp, isDirty: true, status: "NEW");
      await queue.addOperation(
        noteId: noteTemp.id,
        operation: "CREATE",
        payload: noteTemp.toJson(),
      );
      return noteTemp;
    }

    try {
      final token = await _storage.read(key: 'jwt_token');

      final response = await _dio.post(
        Endpoints.notes,
        data: jsonEncode({
          "title": title,
          "contentMd": contentMd,
          "tags": tags?.toList() ?? [],
        }),
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      final created = NoteResponse.fromJson(response.data);
      await localDB.upsertNote(created);

      return created;
    } catch (e) {
      throw Exception("Error creating note: $e");
    }
  }

  Future<NoteResponse> fetchNoteById(String id) async {
    final online = await _isOnline();
    final localDB = NoteLocalDB.instance;

    if (!online) {
      final cached = await localDB.getNoteById(id);
      if (cached != null) return cached;
      throw Exception("Offline and note not found locally.");
    }

    try {
      final token = await _storage.read(key: 'jwt_token');
      if (token == null) throw Exception("No JWT token found");

      final safeId = Uri.encodeComponent(id.trim());

      final response = await _dio.get(
        Endpoints.noteById(safeId),
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      final data = response.data;

      if (data == null || data is! Map<String, dynamic>) {
        final cached = await localDB.getNoteById(id);
        if (cached != null) return cached;
        throw Exception("Note not found");
      }

      final serverNote = NoteResponse.fromJson(Map<String, dynamic>.from(data));
      final cached = await localDB.getNoteById(id);

      if (cached != null) {
        if (cached.updatedAt.isAfter(serverNote.updatedAt)) {
          return cached;
        }
      }

      await localDB.upsertNote(serverNote);
      return serverNote;

    } catch (_) {
      final cached = await localDB.getNoteById(id);
      if (cached != null) return cached;
      throw Exception("Unable to load note");
    }
  }

  Future<NoteResponse> updateNote({
    required String id,
    required String title,
    required String contentMd,
    Set<String>? tags,
  }) async {
    final online = await _isOnline();
    final queue = OfflineQueueDB.instance;
    final localDB = NoteLocalDB.instance;

    if (!online) {
      final updated = NoteResponse(
        id: id,
        title: title,
        contentMd: contentMd,
        tags: tags ?? {},
        visibility: "PRIVATE",
        updatedAt: DateTime.now(),
        canManage: true,
        publicLink: null,
      );

      await localDB.upsertNote(updated, isDirty: true, status: "UPDATED");

      await queue.addOperation(
        noteId: id,
        operation: "UPDATE",
        payload: updated.toJson(),
      );

      return updated;
    }

    try {
      final token = await _storage.read(key: 'jwt_token');

      final response = await _dio.put(
        Endpoints.noteById(id),
        data: jsonEncode({
          "title": title,
          "contentMd": contentMd,
          "tags": tags?.toList() ?? [],
        }),
        options: Options(
          validateStatus: (status) => status! < 500,
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        return NoteResponse.fromJson(response.data);
      } else if (response.statusCode == 400) {
        final msg = response.data['error'] ?? response.data['message'] ?? 'Bad Request';
        throw Exception(msg);
      } else {
        throw Exception("Unexpected error");
      }
    } catch (e) {
      throw Exception("Server error");
    }
  }

  Future<void> shareNoteWithUser({
    required String noteId,
    required String email,
  }) async {
    try {
      final response = await _dio.post(
        '/notes/$noteId/share/user',
        data: {'email': email},
      );
      if (response.statusCode != 200) {
        throw Exception('Unexpected error');
      }
    } on DioException catch (e) {
      if (e.response != null && e.response?.data is Map<String, dynamic>) {
        final data = e.response?.data;
        final errorMessage = data?['error'] ?? 'Unknown error';
        throw Exception(errorMessage);
      } else {
        throw Exception(e.message);
      }
    } catch (e) {
      throw Exception('Error sharing note: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchSharesForNote(String noteId) async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      if (token == null) throw Exception('No JWT token found');

      final response = await _dio.get(
        Endpoints.noteShares(noteId),
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200) {
        final raw = response.data;
        if (raw == null || raw is! List) return [];

        return raw
            .whereType<Map<String, dynamic>>()
            .where((s) => s['email'] != null && s['id'] != null)
            .toList();
      }

      return [];
    } catch (_) {
      return [];
    }
  }

  Future<void> deleteShare(String shareId) async {
    final token = await _storage.read(key: 'jwt_token');
    if (token == null) throw Exception('No JWT token found');

    final response = await _dio.delete(
      Endpoints.deleteShare(shareId),
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception("Failed to delete share");
    }
  }

  Future<Map<String, dynamic>> createPublicLink(String noteId) async {
    final token = await _storage.read(key: 'jwt_token');
    if (token == null) throw Exception('No JWT token found');

    final response = await _dio.post(
      Endpoints.createPublicLink(noteId),
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );

    if (response.statusCode == 200) {
      return response.data;
    } else {
      throw Exception("Failed to create public link");
    }
  }

  Future<void> deletePublicLink(String linkId) async {
    final token = await _storage.read(key: 'jwt_token');
    if (token == null) throw Exception('No JWT token found');

    final response = await _dio.delete(
      Endpoints.deletePublicLink(linkId),
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );

    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception("Failed to delete public link");
    }
  }

  Future<void> deleteNote(String id) async {
    final online = await _isOnline();
    final queue = OfflineQueueDB.instance;
    final localDB = NoteLocalDB.instance;

    if (!online) {
      await localDB.deleteLocal(id);
      await queue.addOperation(
        noteId: id,
        operation: "DELETE",
        payload: {"id": id},
      );
      return;
    }

    try {
      final token = await _storage.read(key: 'jwt_token');
      if (token == null) throw Exception('No JWT token found');

      final response = await _dio.delete(
        Endpoints.noteById(id),
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          validateStatus: (_) => true,
        ),
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        await localDB.deleteLocal(id);
        return;
      }

      await localDB.deleteLocal(id);
      await queue.addOperation(
        noteId: id,
        operation: "DELETE",
        payload: {"id": id},
      );
    } catch (_) {
      await localDB.deleteLocal(id);
      await queue.addOperation(
        noteId: id,
        operation: "DELETE",
        payload: {"id": id},
      );
    }
  }

  Future<NoteResponse> fetchPublicNoteByToken(String token) async {
    try {
      final response = await _dio.get(
        "${Endpoints.baseUrl}/p/$token",
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      if (response.statusCode == 200 && response.data != null) {
        return NoteResponse.fromJson(response.data);
      } else {
        throw Exception("Note not found");
      }
    } on DioException catch (e) {
      final msg = e.response?.data?['error'] ?? e.message;
      throw Exception("Server error: $msg");
    }
  }

  Future<List<NoteResponse>> fetchPublicNotes({String? query}) async {
    if (query == null || query.isEmpty) return [];

    try {
      final response = await _dio.get(
        "${Endpoints.baseUrl}/p/$query",
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      if (response.statusCode == 200 && response.data != null) {
        final note = NoteResponse.fromJson(response.data);
        return [note];
      } else {
        throw Exception("No public note found");
      }
    } on DioException catch (e) {
      final msg = e.response?.data?['error'] ?? e.message;
      throw Exception("Server error: $msg");
    }
  }

  Future<NoteResponse> createNoteOnline({
    required String title,
    required String contentMd,
    required Set<String> tags,
  }) async {
    final token = await _storage.read(key: 'jwt_token');
    if (token == null) throw Exception('No JWT token found');

    final response = await _dio.post(
      Endpoints.notes,
      data: jsonEncode({
        "title": title,
        "contentMd": contentMd,
        "tags": tags.toList(),
      }),
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      ),
    );

    return NoteResponse.fromJson(response.data);
  }

  Future<NoteResponse> updateNoteOnline({
    required String id,
    required String title,
    required String contentMd,
    required Set<String> tags,
  }) async {
    final token = await _storage.read(key: 'jwt_token');
    if (token == null) throw Exception('No JWT token found');

    final response = await _dio.put(
      Endpoints.noteById(id),
      data: jsonEncode({
        "title": title,
        "contentMd": contentMd,
        "tags": tags.toList(),
      }),
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      ),
    );

    return NoteResponse.fromJson(response.data);
  }
}

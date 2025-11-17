import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/note_service.dart';
import '../../models/note_response.dart';

final noteServiceProvider = Provider((ref) => NoteService());

final notesFilteredProvider =
    FutureProvider.autoDispose.family<List<NoteResponse>, NoteFilterParams>(
  (ref, params) async {
    final service = ref.watch(noteServiceProvider);
    return service.fetchNotes(
      query: params.query,
      visibility: params.visibility,
    );
  },
);


final singleNoteProvider =
    FutureProvider.family<NoteResponse, String>((ref, id) async {
  final service = ref.watch(noteServiceProvider);
  return service.fetchNoteById(id);
});

class NoteFilterParams {
  final String? query;
  final String? visibility;

  const NoteFilterParams({this.query, this.visibility});

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NoteFilterParams &&
        other.query == query &&
        other.visibility == visibility;
  }

  @override
  int get hashCode => Object.hash(query, visibility);
}

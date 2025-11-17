import 'package:flutter/material.dart';
import '../features/notes/note_list_page.dart' as notes;
import '../features/public-note/public_notes_page.dart' as public;
import '../features/notes/note_detail_page.dart';
import '../features/notes/add_note_page.dart';
import '../features/auth/login_page.dart';
import '../features/auth/register_page.dart';
import '../features/home_page.dart';
import '../features/public-note/public_note_detail_page.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/home':
        return MaterialPageRoute(builder: (_) => const HomePage());

      case '/login':
        return MaterialPageRoute(builder: (_) => LoginPage());

      case '/register':
        return MaterialPageRoute(builder: (_) => RegisterPage());

      case '/notes':
        return MaterialPageRoute(builder: (_) => const notes.NoteListPage());

      case '/notes/add':
        return MaterialPageRoute(builder: (_) => const AddNotePage());

      case '/notes/detail': {
        final noteId = settings.arguments as String;
        return MaterialPageRoute(builder: (_) => NoteDetailPage(noteId: noteId));
      }

      case '/public-notes':
        return MaterialPageRoute(builder: (_) => const public.PublicNotesPage());

      case '/public-detail': {
        final noteId = settings.arguments as String;
        return MaterialPageRoute(builder: (_) => PublicNoteDetailPage(noteId: noteId));
      }

      default:
        return MaterialPageRoute(builder: (_) => const HomePage());
    }
  }
}
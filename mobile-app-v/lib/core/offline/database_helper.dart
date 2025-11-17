import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _db;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'notes_suite.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {

    await db.execute('''
      CREATE TABLE notes_local (
        id TEXT PRIMARY KEY,
        title TEXT,
        content_md TEXT,
        visibility TEXT,
        tags TEXT,
        updated_at TEXT,
        public_link TEXT,
        can_manage INTEGER,
        is_dirty INTEGER DEFAULT 0,
        status TEXT DEFAULT 'SYNCED'
      )
    ''');

    await db.execute('''
      CREATE TABLE offline_ops (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        note_id TEXT,
        operation TEXT,   -- CREATE / UPDATE / DELETE
        payload TEXT,
        ts TEXT
      )
    ''');
  }
}

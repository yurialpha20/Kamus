import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../models/dictionary_entry.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'dictionary.db');

    // Copy database from assets if not exists
    if (!await File(path).exists()) {
      // Load from assets
      ByteData data = await _loadAsset('assets/database/dictionary.db');
      List<int> bytes =
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);

      await File(path).writeAsBytes(bytes, flush: true);
    }

    return await openDatabase(path);
  }

  Future<ByteData> _loadAsset(String path) async {
    return await DefaultAssetBundle.of(null).load(path);
  }

  // Search using FTS5
  Future<List<DictionaryEntry>> searchByDefinition(String query) async {
    final db = await database;
    final results = await db.rawQuery(
      '''
      SELECT DISTINCT e.id, e.kanji, e.kana, e.definition
      FROM entries e
      WHERE e.id IN (
        SELECT rowid FROM entries_fts WHERE entries_fts MATCH ?
      )
      LIMIT 100
      ''',
      [query],
    );

    return results.map((map) => DictionaryEntry.fromMap(map)).toList();
  }

  // Search by kanji
  Future<List<DictionaryEntry>> searchByKanji(String kanji) async {
    final db = await database;
    final results = await db.query(
      'entries',
      where: 'kanji LIKE ?',
      whereArgs: ['%$kanji%'],
      limit: 100,
    );

    return results.map((map) => DictionaryEntry.fromMap(map)).toList();
  }

  // Search by kana (romaji)
  Future<List<DictionaryEntry>> searchByKana(String kana) async {
    final db = await database;
    final results = await db.query(
      'entries',
      where: 'kana LIKE ?',
      whereArgs: ['%$kana%'],
      limit: 100,
    );

    return results.map((map) => DictionaryEntry.fromMap(map)).toList();
  }

  // Get entry by ID
  Future<DictionaryEntry?> getEntryById(int id) async {
    final db = await database;
    final results = await db.query(
      'entries',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (results.isNotEmpty) {
      return DictionaryEntry.fromMap(results.first);
    }
    return null;
  }

  // Get all entries count
  Future<int> getTotalEntries() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM entries');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}

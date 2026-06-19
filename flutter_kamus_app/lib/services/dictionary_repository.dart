import '../models/dictionary_entry.dart';
import 'database_service.dart';

class DictionaryRepository {
  final DatabaseService _databaseService = DatabaseService();

  // Search dengan multiple methods
  Future<List<DictionaryEntry>> search(String query) async {
    if (query.isEmpty) return [];

    // Try FTS5 search first (Indonesian definitions)
    List<DictionaryEntry> results = await _databaseService.searchByDefinition(query);
    
    if (results.isNotEmpty) return results;

    // If no results, try kanji search
    results = await _databaseService.searchByKanji(query);
    if (results.isNotEmpty) return results;

    // Finally try kana search
    results = await _databaseService.searchByKana(query);
    return results;
  }

  // Search specifically by definition (Indonesian)
  Future<List<DictionaryEntry>> searchDefinition(String query) async {
    if (query.isEmpty) return [];
    return await _databaseService.searchByDefinition(query);
  }

  // Search by kanji
  Future<List<DictionaryEntry>> searchKanji(String kanji) async {
    if (kanji.isEmpty) return [];
    return await _databaseService.searchByKanji(kanji);
  }

  // Search by kana/romaji
  Future<List<DictionaryEntry>> searchKana(String kana) async {
    if (kana.isEmpty) return [];
    return await _databaseService.searchByKana(kana);
  }

  // Get entry detail
  Future<DictionaryEntry?> getEntry(int id) async {
    return await _databaseService.getEntryById(id);
  }

  // Get total entries
  Future<int> getTotalEntries() async {
    return await _databaseService.getTotalEntries();
  }
}

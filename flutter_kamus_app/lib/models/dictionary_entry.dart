class DictionaryEntry {
  final int id;
  final String kanji;
  final String kana;
  final String definition;

  DictionaryEntry({
    required this.id,
    required this.kanji,
    required this.kana,
    required this.definition,
  });

  factory DictionaryEntry.fromMap(Map<String, dynamic> map) {
    return DictionaryEntry(
      id: map['id'] ?? 0,
      kanji: map['kanji'] ?? '',
      kana: map['kana'] ?? '',
      definition: map['definition'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'kanji': kanji,
      'kana': kana,
      'definition': definition,
    };
  }
}

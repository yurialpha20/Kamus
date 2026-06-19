# Database Information - Kamus Jepang-Indonesia

## Overview

Database SQLite dengan FTS5 (Full Text Search) yang berisi 299,833 entri kamus Jepang-Indonesia.

## Database Statistics

| Metric | Value |
|--------|-------|
| **Total Entries** | 299,833 |
| **Database Size** | 117 MB |
| **Format** | SQLite 3 |
| **Search Type** | FTS5 (Full Text Search) |
| **Language Pair** | Jepang ↔ Indonesia |
| **Source** | JIDict V.1 |

## Schema

### Table: entries

Tabel utama yang menyimpan data kamus.

```sql
CREATE TABLE entries (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    kanji TEXT,
    kana TEXT,
    definition TEXT
);
```

| Column | Type | Description |
|--------|------|-------------|
| id | INTEGER | Unique identifier (auto-increment) |
| kanji | TEXT | Karakter kanji (Jepang) |
| kana | TEXT | Hiragana/Katakana (romaji Jepang) |
| definition | TEXT | Definisi dalam Bahasa Indonesia |

### Indexes

```sql
CREATE INDEX idx_kanji ON entries(kanji);
CREATE INDEX idx_kana ON entries(kana);
```

Index ini mempercepat pencarian berdasarkan kanji dan kana.

### Virtual Table: entries_fts

Tabel virtual FTS5 untuk pencarian teks penuh di definisi.

```sql
CREATE VIRTUAL TABLE entries_fts USING fts5(
    kanji,
    kana,
    definition,
    content='entries',
    content_rowid='id'
);
```

## Data Examples

### Entry 1: 面白い (menarik)

```
id: 9974
kanji: 面白い
kana: おもしろい
definition: 1. menarik;
2. memikat;
3. menggugah minat;
4. menghibur;
5. lucu;
6. komikal;
7. menyenangkan;
...
```

### Entry 2: 玩具 (mainan)

```
id: 9987
kanji: 玩具
kana: おもちゃ
definition: 1. benda yang dimainkan oleh anak-anak;
2. produk yang digunakan untuk hiburan;
3. benda yang digunakan untuk bersenang-senang...
```

## Search Performance

### FTS5 Search (Definisi)

Menggunakan Full Text Search untuk pencarian di definisi Bahasa Indonesia.

```sql
SELECT DISTINCT e.id, e.kanji, e.kana, e.definition
FROM entries e
WHERE e.id IN (
    SELECT rowid FROM entries_fts WHERE entries_fts MATCH ?
)
LIMIT 100;
```

**Performance**: < 100ms untuk 299,833 entries

**Example**:
```
Query: "makanan yang dimakan"
Results: ~50-100 entries dengan definisi yang cocok
Time: ~50ms
```

### Index Search (Kanji/Kana)

Menggunakan index untuk pencarian cepat.

```sql
SELECT * FROM entries WHERE kanji LIKE ? LIMIT 100;
SELECT * FROM entries WHERE kana LIKE ? LIMIT 100;
```

**Performance**: < 50ms untuk pencarian dengan index

**Example**:
```
Query: "食" (kanji)
Results: ~200+ entries dengan kanji 食
Time: ~30ms
```

## Memory Usage

| Operation | Memory |
|-----------|--------|
| App Startup | ~50 MB |
| After Search | ~80-100 MB |
| Peak (100+ results) | ~150 MB |
| Database Connection | ~10 MB |

## Optimization Techniques

### 1. Batch Loading

Data dimuat dalam batch 1000 entri untuk efisiensi:

```python
batch_size = 1000
entries_to_insert = []

for term in terms:
    entries_to_insert.append((kanji, kana, definition))
    
    if len(entries_to_insert) >= batch_size:
        cursor.executemany('INSERT INTO entries VALUES (?, ?, ?)', 
                          entries_to_insert)
        entries_to_insert = []
```

### 2. FTS5 Indexing

Full Text Search untuk pencarian instan di teks panjang:

```sql
INSERT INTO entries_fts(rowid, kanji, kana, definition) 
SELECT id, kanji, kana, definition FROM entries;
```

### 3. Column Indexing

Index pada kolom yang sering dicari:

```sql
CREATE INDEX idx_kanji ON entries(kanji);
CREATE INDEX idx_kana ON entries(kana);
```

## Database Conversion Process

### Step 1: Extract from JIDict

Data JIDict V.1 (format Yomitan) dikonversi ke SQLite:

```python
# Load term_bank_*.json files
for bank_file in glob.glob('JIDict_data/term_bank_*.json'):
    with open(bank_file, 'r', encoding='utf-8') as f:
        terms = json.load(f)
        # Process each term
```

### Step 2: Create Tables

```python
cursor.execute('''
    CREATE TABLE entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kanji TEXT,
        kana TEXT,
        definition TEXT
    )
''')
```

### Step 3: Create Indexes

```python
cursor.execute('CREATE INDEX idx_kanji ON entries(kanji)')
cursor.execute('CREATE INDEX idx_kana ON entries(kana)')
```

### Step 4: Create FTS5

```python
cursor.execute('''
    CREATE VIRTUAL TABLE entries_fts USING fts5(
        kanji, kana, definition,
        content='entries',
        content_rowid='id'
    )
''')
```

### Step 5: Populate FTS

```python
cursor.execute('''
    INSERT INTO entries_fts(rowid, kanji, kana, definition) 
    SELECT id, kanji, kana, definition FROM entries
''')
```

## Backup & Recovery

### Backup Database

```bash
# Backup database
cp assets/database/dictionary.db dictionary.db.backup

# Verify backup
sqlite3 dictionary.db.backup "SELECT COUNT(*) FROM entries;"
```

### Restore Database

```bash
# Restore from backup
cp dictionary.db.backup assets/database/dictionary.db

# Verify
sqlite3 assets/database/dictionary.db "SELECT COUNT(*) FROM entries;"
```

## Maintenance

### Verify Database Integrity

```bash
sqlite3 dictionary.db "PRAGMA integrity_check;"
```

Expected output: `ok`

### Check Index Status

```bash
sqlite3 dictionary.db ".indices entries"
```

Expected output:
```
idx_kanji
idx_kana
```

### Analyze Database

```bash
sqlite3 dictionary.db "ANALYZE;"
```

### Vacuum Database

```bash
sqlite3 dictionary.db "VACUUM;"
```

## SQL Queries Reference

### Count Total Entries

```sql
SELECT COUNT(*) FROM entries;
-- Result: 299833
```

### Search by Definition (FTS5)

```sql
SELECT * FROM entries 
WHERE id IN (
    SELECT rowid FROM entries_fts 
    WHERE entries_fts MATCH 'makanan'
)
LIMIT 10;
```

### Search by Kanji

```sql
SELECT * FROM entries 
WHERE kanji LIKE '%食%' 
LIMIT 10;
```

### Search by Kana

```sql
SELECT * FROM entries 
WHERE kana LIKE '%たべ%' 
LIMIT 10;
```

### Get Entry by ID

```sql
SELECT * FROM entries WHERE id = 9974;
```

### Find Entries with Specific Kanji

```sql
SELECT * FROM entries 
WHERE kanji = '面白い' 
LIMIT 5;
```

## FTS5 Query Syntax

### Basic Match

```sql
-- Match single word
SELECT * FROM entries_fts WHERE entries_fts MATCH 'makanan';
```

### AND Query

```sql
-- Match all words
SELECT * FROM entries_fts WHERE entries_fts MATCH 'makanan AND dimakan';
```

### OR Query

```sql
-- Match any word
SELECT * FROM entries_fts WHERE entries_fts MATCH 'makanan OR makan';
```

### NOT Query

```sql
-- Exclude word
SELECT * FROM entries_fts WHERE entries_fts MATCH 'makanan NOT hewan';
```

### Phrase Query

```sql
-- Match exact phrase
SELECT * FROM entries_fts WHERE entries_fts MATCH '"makanan yang dimakan"';
```

## Performance Tips

1. **Use FTS5 for Definition Search**: Lebih cepat dari LIKE untuk teks panjang
2. **Use Index for Kanji/Kana**: Index sudah ada, gunakan LIKE atau =
3. **Limit Results**: Selalu gunakan LIMIT untuk menghindari memory overload
4. **Batch Operations**: Gunakan batch insert untuk operasi besar
5. **Close Connection**: Tutup database connection setelah selesai

## Troubleshooting

### Database Corrupted

```bash
# Check integrity
sqlite3 dictionary.db "PRAGMA integrity_check;"

# If corrupted, restore from backup
cp dictionary.db.backup dictionary.db
```

### Slow Search

```bash
# Analyze database
sqlite3 dictionary.db "ANALYZE;"

# Check index
sqlite3 dictionary.db ".indices entries"

# Rebuild index if needed
sqlite3 dictionary.db "REINDEX;"
```

### High Memory Usage

- Reduce LIMIT in queries
- Close unused database connections
- Clear search results cache

## File Locations

| File | Location | Size |
|------|----------|------|
| Database | `assets/database/dictionary.db` | 117 MB |
| Backup | `dictionary.db.backup` | 117 MB |
| Conversion Script | `convert_to_sqlite.py` | ~2 KB |

## Version History

### v1.0.0
- Initial database creation
- 299,833 entries from JIDict V.1
- FTS5 implementation
- Index optimization
- Database size: 117 MB

## References

- SQLite Documentation: https://www.sqlite.org/docs.html
- FTS5 Guide: https://www.sqlite.org/fts5.html
- JIDict: https://github.com/phi-li-a/PhiliaArchive
- Yomitan Format: https://github.com/yomidevs/yomitan

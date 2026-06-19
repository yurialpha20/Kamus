import 'package:flutter/material.dart';
import '../models/dictionary_entry.dart';
import '../services/dictionary_repository.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final DictionaryRepository _repository = DictionaryRepository();
  List<DictionaryEntry> _searchResults = [];
  bool _isLoading = false;
  int _totalEntries = 0;
  String _searchType = 'all'; // all, definition, kanji, kana

  @override
  void initState() {
    super.initState();
    _loadTotalEntries();
  }

  Future<void> _loadTotalEntries() async {
    final total = await _repository.getTotalEntries();
    setState(() {
      _totalEntries = total;
    });
  }

  Future<void> _performSearch(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      List<DictionaryEntry> results;

      switch (_searchType) {
        case 'definition':
          results = await _repository.searchDefinition(query);
          break;
        case 'kanji':
          results = await _repository.searchKanji(query);
          break;
        case 'kana':
          results = await _repository.searchKana(query);
          break;
        default:
          results = await _repository.search(query);
      }

      setState(() {
        _searchResults = results;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kamus Jepang-Indonesia'),
        elevation: 2,
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Info banner
          Container(
            color: Colors.blue[50],
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Database: $_totalEntries entri',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.blue[900],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Pencarian offline dengan FTS5',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blue[700],
                  ),
                ),
              ],
            ),
          ),
          // Search box
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Cari kanji, kana, atau arti...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchResults = [];
                              });
                            },
                          )
                        : null,
                  ),
                  onChanged: (value) {
                    setState(() {});
                    _performSearch(value);
                  },
                ),
                const SizedBox(height: 12),
                // Search type selector
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildSearchTypeButton('all', 'Semua'),
                      const SizedBox(width: 8),
                      _buildSearchTypeButton('definition', 'Arti'),
                      const SizedBox(width: 8),
                      _buildSearchTypeButton('kanji', 'Kanji'),
                      const SizedBox(width: 8),
                      _buildSearchTypeButton('kana', 'Kana'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Results
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : _searchResults.isEmpty
                    ? Center(
                        child: Text(
                          _searchController.text.isEmpty
                              ? 'Mulai pencarian...'
                              : 'Tidak ada hasil',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 16,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _searchResults.length,
                        itemBuilder: (context, index) {
                          final entry = _searchResults[index];
                          return _buildEntryCard(entry, context);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchTypeButton(String type, String label) {
    final isSelected = _searchType == type;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _searchType = type;
        });
        _performSearch(_searchController.text);
      },
      backgroundColor: Colors.grey[200],
      selectedColor: Colors.blue[300],
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black87,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  Widget _buildEntryCard(DictionaryEntry entry, BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        title: Text(
          entry.kanji.isNotEmpty ? entry.kanji : entry.kana,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (entry.kana.isNotEmpty)
              Text(
                entry.kana,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            const SizedBox(height: 4),
            Text(
              entry.definition.split('\n').first,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[700],
              ),
            ),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailScreen(entry: entry),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

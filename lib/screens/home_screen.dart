import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../models/note_model.dart';
import '../services/note_service.dart';
import '../utils/constants.dart';
import '../widgets/note_card.dart';
import '../widgets/search_bar.dart';
import '../widgets/empty_state.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final NoteService noteService;

  const HomeScreen({Key? key, required this.noteService}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late TextEditingController _searchController;
  List<Note> _filteredNotes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _loadNotes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    setState(() => _isLoading = true);
    final notes = await widget.noteService.getAllNotes();
    setState(() {
      _filteredNotes = notes;
      _isLoading = false;
    });
  }

  void _onSearch(String keyword) async {
    final filtered = await widget.noteService.searchNotes(keyword);
    setState(() => _filteredNotes = filtered);
  }

  Future<void> _deleteNote(String noteId) async {
    await widget.noteService.deleteNote(noteId);
    await _loadNotes();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ghi chú đã được xóa'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _navigateToDetail({Note? note}) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => DetailScreen(
          noteService: widget.noteService,
          note: note,
        ),
      ),
    );

    if (result == true) {
      await _loadNotes();
      _searchController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Smart Note - $STUDENT_NAME - $STUDENT_ID',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Search Bar
          AppSearchBar(
            controller: _searchController,
            onChanged: _onSearch,
          ),
          // Note List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredNotes.isEmpty
                    ? const EmptyState()
                    : RefreshIndicator(
                        onRefresh: _loadNotes,
                        child: MasonryGridView.count(
                          crossAxisCount: 2,
                          itemCount: _filteredNotes.length,
                          padding: const EdgeInsets.all(12),
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          itemBuilder: (context, index) {
                            final note = _filteredNotes[index];
                            return NoteCard(
                              note: note,
                              onTap: () => _navigateToDetail(note: note),
                              onDelete: () => _deleteNote(note.id),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToDetail(),
        tooltip: 'Tạo ghi chú mới',
        shape: const CircleBorder(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

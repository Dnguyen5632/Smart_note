import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/note_model.dart';
import '../services/note_service.dart';
import '../utils/constants.dart';

class DetailScreen extends StatefulWidget {
  final NoteService noteService;
  final Note? note;

  const DetailScreen({
    Key? key,
    required this.noteService,
    this.note,
  }) : super(key: key);

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> with WidgetsBindingObserver {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late Note _currentNote;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeNote();
    _titleController = TextEditingController(text: _currentNote.title);
    _contentController = TextEditingController(text: _currentNote.content);
    _titleController.addListener(() => _onTextChanged());
    _contentController.addListener(() => _onTextChanged());
  }

  Timer? _debounceTimer;
  
  void _onTextChanged() {
    _hasChanges = true;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(seconds: 1), () async {
      if (_hasChanges) {
        await _saveNote();
        _hasChanges = false;
      }
    });
  }

  void _initializeNote() {
    if (widget.note != null) {
      _currentNote = widget.note!;
    } else {
      _currentNote = Note(
        title: '',
        content: '',
        studentName: STUDENT_NAME,
        studentId: STUDENT_ID,
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _debounceTimer?.cancel();
    if (_hasChanges) {
      // Fire-and-forget final save; don't await in dispose
      _saveNote();
      _hasChanges = false;
    }
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      // App is going to background or becoming inactive — ensure save
      if (_hasChanges) {
        _saveNote();
        _hasChanges = false;
      }
    }
  }

  Future<void> _saveNote() async {
    if (_titleController.text.trim().isEmpty && _contentController.text.trim().isEmpty) {
      return;
    }

    final updatedNote = _currentNote.copyWith(
      title: _titleController.text,
      content: _contentController.text,
      updatedAt: DateTime.now(),
    );

    if (widget.note == null) {
      // Tạo ghi chú mới
      await widget.noteService.createNote(updatedNote);
    } else {
      // Cập nhật ghi chú cũ
      await widget.noteService.updateNote(updatedNote);
    }
  }

  Future<bool> _onWillPop() async {
    if (_hasChanges && (_titleController.text.trim().isNotEmpty || _contentController.text.trim().isNotEmpty)) {
      await _saveNote();
    }
    if (mounted) {
      Navigator.of(context).pop(true);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final dateFormatter = DateFormat(DATE_FORMAT);
    final formattedDate = dateFormatter.format(_currentNote.updatedAt);

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Smart Note'),
          centerTitle: true,
          elevation: 0,
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Center(
                child: Text(
                  formattedDate,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Title TextField
                TextField(
                  controller: _titleController,
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Tiêu đề ghi chú',
                    hintStyle: TextStyle(
                      fontSize: 20,
                      color: Colors.grey,
                    ),
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(color: Colors.grey),
                const SizedBox(height: 16),
                // Content TextField
                TextField(
                  controller: _contentController,
                  maxLines: null,
                  minLines: 10,
                  style: const TextStyle(fontSize: 16, height: 1.5),
                  decoration: const InputDecoration(
                    hintText: 'Nhập nội dung ghi chú...',
                    hintStyle: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

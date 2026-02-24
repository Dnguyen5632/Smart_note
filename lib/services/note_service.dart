import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note_model.dart';
import '../utils/constants.dart';

class NoteService {
  late SharedPreferences _prefs;

  /// Khởi tạo NoteService
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Lấy tất cả ghi chú từ SharedPreferences
  Future<List<Note>> getAllNotes() async {
    try {
      final jsonString = _prefs.getString(STORAGE_KEY);
      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((json) => Note.fromJson(json)).toList();
    } catch (e) {
      print('Error loading notes: $e');
      return [];
    }
  }

  /// Lấy một ghi chú theo ID
  Future<Note?> getNoteById(String id) async {
    final notes = await getAllNotes();
    try {
      return notes.firstWhere((note) => note.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Tạo ghi chú mới
  Future<void> createNote(Note note) async {
    final notes = await getAllNotes();
    final index = notes.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      // If a note with same id exists, replace it (avoid duplicates)
      notes[index] = note;
    } else {
      notes.add(note);
    }
    await saveToStorage(notes);
  }

  /// Cập nhật ghi chú
  Future<void> updateNote(Note updatedNote) async {
    final notes = await getAllNotes();
    final index = notes.indexWhere((note) => note.id == updatedNote.id);
    if (index != -1) {
      notes[index] = updatedNote;
      await saveToStorage(notes);
    }
  }

  /// Xóa ghi chú
  Future<void> deleteNote(String id) async {
    final notes = await getAllNotes();
    notes.removeWhere((note) => note.id == id);
    await saveToStorage(notes);
  }

  /// Tìm kiếm ghi chú theo từ khóa
  Future<List<Note>> searchNotes(String keyword) async {
    final notes = await getAllNotes();
    if (keyword.isEmpty) {
      return notes;
    }
    final lowerKeyword = keyword.toLowerCase();
    return notes
        .where((note) => note.title.toLowerCase().contains(lowerKeyword))
        .toList();
  }

  /// Lưu danh sách ghi chú vào SharedPreferences
  Future<void> saveToStorage(List<Note> notes) async {
    try {
      final jsonList = notes.map((note) => note.toJson()).toList();
      final jsonString = jsonEncode(jsonList);
      await _prefs.setString(STORAGE_KEY, jsonString);
    } catch (e) {
      print('Error saving notes: $e');
    }
  }

  /// Xóa tất cả dữ liệu (cho mục đích debug)
  Future<void> clearAllNotes() async {
    await _prefs.remove(STORAGE_KEY);
  }
}

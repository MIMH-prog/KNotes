import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note.dart';

class StorageService {
  static final StorageService instance = StorageService._init();
  static const String _notesKey = 'knotes_all_notes';
  static int _nextId = 1;

  StorageService._init();

  // Inicializar el servicio
  Future<void> init() async {
    final notes = await getAllNotes();
    if (notes.isNotEmpty) {
      _nextId = notes.map((n) => n.id ?? 0).reduce((a, b) => a > b ? a : b) + 1;
    }
  }

  // Crear una nueva nota
  Future<Note> createNote(Note note) async {
    final prefs = await SharedPreferences.getInstance();
    final notes = await getAllNotes();

    final newNote = note.copyWith(id: _nextId++);
    notes.add(newNote);

    await _saveNotes(prefs, notes);
    return newNote;
  }

  // Leer todas las notas
  Future<List<Note>> getAllNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final notesJson = prefs.getString(_notesKey);

    if (notesJson == null || notesJson.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> notesList = json.decode(notesJson);
      return notesList.map((json) => Note.fromMap(json)).toList();
    } catch (e) {
      // Error al cargar las notas, retornar lista vacía
      return [];
    }
  }

  // Actualizar una nota
  Future<int> updateNote(Note note) async {
    final prefs = await SharedPreferences.getInstance();
    final notes = await getAllNotes();

    final index = notes.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      notes[index] = note;
      await _saveNotes(prefs, notes);
      return 1;
    }
    return 0;
  }

  // Eliminar una nota
  Future<int> deleteNote(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final notes = await getAllNotes();

    final initialLength = notes.length;
    notes.removeWhere((note) => note.id == id);

    if (notes.length < initialLength) {
      await _saveNotes(prefs, notes);
      return 1;
    }
    return 0;
  }

  // Guardar notas en SharedPreferences
  Future<void> _saveNotes(SharedPreferences prefs, List<Note> notes) async {
    final notesJson = json.encode(notes.map((n) => n.toMap()).toList());
    await prefs.setString(_notesKey, notesJson);
  }

  // Limpiar todas las notas (útil para testing)
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_notesKey);
    _nextId = 1;
  }
}

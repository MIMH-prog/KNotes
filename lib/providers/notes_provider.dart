import 'package:flutter/foundation.dart';
import '../models/note.dart';
import '../services/storage_service.dart';

enum SortOption {
  dateNewest,
  dateOldest,
  alphabeticalAZ,
  alphabeticalZA,
}

class NotesProvider with ChangeNotifier {
  List<Note> _notes = [];
  List<Note> _filteredNotes = [];
  SortOption _currentSort = SortOption.dateNewest;
  String _searchQuery = '';

  List<Note> get notes => _filteredNotes;
  SortOption get currentSort => _currentSort;
  String get searchQuery => _searchQuery;

  final StorageService _storageService = StorageService.instance;

  // Cargar todas las notas
  Future<void> loadNotes() async {
    await _storageService.init();
    _notes = await _storageService.getAllNotes();
    _applyFiltersAndSort();
    notifyListeners();
  }

  // Agregar una nueva nota
  Future<void> addNote(String title, String description) async {
    final note = Note(
      title: title,
      description: description,
      createdAt: DateTime.now(),
    );
    final createdNote = await _storageService.createNote(note);
    _notes.add(createdNote);
    _applyFiltersAndSort();
    notifyListeners();
  }

  // Eliminar una nota
  Future<void> deleteNote(int id) async {
    await _storageService.deleteNote(id);
    _notes.removeWhere((note) => note.id == id);
    _applyFiltersAndSort();
    notifyListeners();
  }

  // Actualizar una nota
  Future<void> updateNote(Note note) async {
    await _storageService.updateNote(note);
    final index = _notes.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      _notes[index] = note;
      _applyFiltersAndSort();
      notifyListeners();
    }
  }

  // Buscar notas
  void searchNotes(String query) {
    _searchQuery = query;
    _applyFiltersAndSort();
    notifyListeners();
  }

  // Cambiar el ordenamiento
  void changeSortOption(SortOption option) {
    _currentSort = option;
    _applyFiltersAndSort();
    notifyListeners();
  }

  // Aplicar filtros y ordenamiento
  void _applyFiltersAndSort() {
    // Filtrar por búsqueda
    if (_searchQuery.isEmpty) {
      _filteredNotes = List.from(_notes);
    } else {
      _filteredNotes = _notes.where((note) {
        return note.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            note.description.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    // Ordenar
    switch (_currentSort) {
      case SortOption.dateNewest:
        _filteredNotes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case SortOption.dateOldest:
        _filteredNotes.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case SortOption.alphabeticalAZ:
        _filteredNotes.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
        break;
      case SortOption.alphabeticalZA:
        _filteredNotes.sort((a, b) => b.title.toLowerCase().compareTo(a.title.toLowerCase()));
        break;
    }
  }
}

import 'package:flutter/material.dart';

import '../models/diary_entry.dart';
import '../services/diary_service.dart';

class DiaryProvider extends ChangeNotifier {
  final DiaryService _service;

  DiaryProvider({DiaryService? service}) : _service = service ?? DiaryService();

  List<DiaryEntry> _entries = [];
  bool _isLoading = false;
  String? _error;

  List<DiaryEntry> get entries => _entries;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadEntries() async {
    _isLoading = true;
    _error = null;
    _entries = [];
    notifyListeners();

    try {
      _entries = await _service.getEntries();
    } catch (e) {
      _error = 'Could not load your diary entries.';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addEntry(DiaryEntry entry) async {
    try {
      await _service.addEntry(entry);
      await loadEntries();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateEntry(DiaryEntry entry) async {
    try {
      await _service.updateEntry(entry);
      await loadEntries();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteEntry(DiaryEntry entry) async {
    try {
      await _service.deleteEntry(entry.id);
      _entries.remove(entry);
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }
}

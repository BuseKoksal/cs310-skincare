import 'package:skincare_routine/models/diary_entry.dart';
import 'package:skincare_routine/services/diary_service.dart';

class FakeDiaryService implements DiaryService {
  List<DiaryEntry> saved = [];
  bool shouldFail = false;

  @override
  String get userId => 'fake-user';

  @override
  Future<List<DiaryEntry>> getEntries() async {
    if (shouldFail) throw Exception('network error');
    return List.of(saved);
  }

  @override
  Future<void> addEntry(DiaryEntry entry) async {
    if (shouldFail) throw Exception('network error');
    saved.add(entry);
  }

  @override
  Future<void> updateEntry(DiaryEntry entry) async {
    if (shouldFail) throw Exception('network error');
    saved = saved.map((e) => e.id == entry.id ? entry : e).toList();
  }

  @override
  Future<void> deleteEntry(String id) async {
    if (shouldFail) throw Exception('network error');
    saved.removeWhere((e) => e.id == id);
  }
}

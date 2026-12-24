import 'package:flutter_test/flutter_test.dart';
import 'package:skincare_routine/models/diary_entry.dart';
import 'package:skincare_routine/providers/diary_provider.dart';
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

DiaryEntry makeEntry(String id, int rating) {
  return DiaryEntry(
    id: id,
    date: DateTime(2026, 12, 25),
    rating: rating,
    note: 'note $id',
  );
}

void main() {
  late FakeDiaryService service;
  late DiaryProvider provider;

  setUp(() {
    service = FakeDiaryService();
    provider = DiaryProvider(service: service);
  });

  test('loadEntries gets the entries from the service', () async {
    service.saved = [makeEntry('1', 3), makeEntry('2', 5)];

    await provider.loadEntries();

    expect(provider.entries.length, 2);
    expect(provider.isLoading, false);
    expect(provider.error, isNull);
  });

  test('loadEntries shows an error when the service fails', () async {
    service.shouldFail = true;

    await provider.loadEntries();

    expect(provider.error, isNotNull);
    expect(provider.isLoading, false);
  });

  test('addEntry adds the entry and returns true', () async {
    final ok = await provider.addEntry(makeEntry('1', 4));

    expect(ok, true);
    expect(provider.entries.length, 1);
    expect(provider.entries.first.rating, 4);
  });

  test('addEntry returns false when saving fails', () async {
    service.shouldFail = true;

    final ok = await provider.addEntry(makeEntry('1', 4));

    expect(ok, false);
  });

  test('deleteEntry removes the entry from the list', () async {
    service.saved = [makeEntry('1', 3), makeEntry('2', 5)];
    await provider.loadEntries();

    await provider.deleteEntry(provider.entries.first);

    expect(provider.entries.length, 1);
    expect(provider.entries.first.id, '2');
  });
}

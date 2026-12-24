import 'package:flutter_test/flutter_test.dart';
import 'package:skincare_routine/models/diary_entry.dart';

void main() {
  group('DiaryEntry', () {
    test('toMap and fromMap keep the same values', () {
      final entry = DiaryEntry(
        id: 'a1',
        date: DateTime(2026, 12, 24),
        rating: 4,
        note: 'Skin felt hydrated',
      );

      final copy = DiaryEntry.fromMap('a1', entry.toMap());

      expect(copy.id, 'a1');
      expect(copy.date, DateTime(2026, 12, 24));
      expect(copy.rating, 4);
      expect(copy.note, 'Skin felt hydrated');
    });

    test('fromMap uses default values when fields are missing', () {
      final entry = DiaryEntry.fromMap('a2', {});

      expect(entry.id, 'a2');
      expect(entry.rating, 0);
      expect(entry.note, '');
    });

    test('fromMap does not crash when fields have the wrong type', () {
      final entry = DiaryEntry.fromMap('a3', {
        'date': 12345,
        'rating': '4',
        'note': null,
      });

      expect(entry.rating, 4);
      expect(entry.note, '');
    });
  });
}

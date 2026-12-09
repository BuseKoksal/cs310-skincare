class DiaryEntry {
  final String id;
  final DateTime date;
  final int rating;
  final String note;

  const DiaryEntry({
    required this.id,
    required this.date,
    required this.rating,
    required this.note,
  });

  factory DiaryEntry.fromMap(String id, Map<String, dynamic> map) {
    return DiaryEntry(
      id: id,
      date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
      rating: map['rating'] ?? 0,
      note: map['note'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'rating': rating,
      'note': note,
    };
  }
}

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
    final date = map['date'];
    final rating = map['rating'];
    final note = map['note'];

    return DiaryEntry(
      id: id,
      date: date is String
          ? DateTime.tryParse(date) ?? DateTime.now()
          : DateTime.now(),
      rating: rating is int ? rating : int.tryParse('$rating') ?? 0,
      note: note is String ? note : '',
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

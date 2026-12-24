import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:skincare_routine/models/diary_entry.dart';
import 'package:skincare_routine/providers/diary_provider.dart';
import 'package:skincare_routine/screens/diary/diary_screen.dart';

import 'fake_diary_service.dart';

Widget buildDiary(FakeDiaryService service) {
  return ChangeNotifierProvider(
    create: (_) => DiaryProvider(service: service),
    child: const MaterialApp(home: DiaryScreen()),
  );
}

void main() {
  testWidgets('shows a message when there are no entries', (tester) async {
    await tester.pumpWidget(buildDiary(FakeDiaryService()));
    await tester.pumpAndSettle();

    expect(find.textContaining('No entries yet.'), findsOneWidget);
  });

  testWidgets('shows the saved entries in a list', (tester) async {
    final service = FakeDiaryService();
    service.saved = [
      DiaryEntry(
        id: '1',
        date: DateTime.now(),
        rating: 4,
        note: 'Less redness today',
      ),
    ];

    await tester.pumpWidget(buildDiary(service));
    await tester.pumpAndSettle();

    expect(find.text('4/5 - Less redness today'), findsOneWidget);
    expect(find.textContaining('No entries yet.'), findsNothing);
  });

  testWidgets('shows an error and a retry button when loading fails',
      (tester) async {
    final service = FakeDiaryService()..shouldFail = true;

    await tester.pumpWidget(buildDiary(service));
    await tester.pumpAndSettle();

    expect(find.text('Could not load your diary entries.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });
}

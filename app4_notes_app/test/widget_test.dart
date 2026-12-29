import 'package:app4_notes_app/main.dart';
import 'package:app4_notes_app/models/note.dart';
import 'package:app4_notes_app/services/notes_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Note serializes and deserializes cleanly', () {
    final now = DateTime(2026, 12, 29, 10, 30);
    final original = Note(
      id: '1',
      title: 'CSC 307 Assignment',
      body: 'Finish Flutter notes app',
      createdAt: now,
      updatedAt: now,
      isPinned: true,
      isCompleted: false,
    );

    final restored = Note.fromJson(original.toJson());
    expect(restored.id, original.id);
    expect(restored.title, original.title);
    expect(restored.body, original.body);
    expect(restored.createdAt, original.createdAt);
    expect(restored.updatedAt, original.updatedAt);
    expect(restored.isPinned, isTrue);
    expect(restored.isCompleted, isFalse);
  });

  testWidgets('creates, searches, persists, and deletes notes', (tester) async {
    final storage = NotesStorage();
    await tester.pumpWidget(NotesApp(storage: storage));
    await tester.pumpAndSettle();

    expect(find.text('No notes yet'), findsOneWidget);

    await tester.tap(find.text('New note'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Title'),
      'Buy textbooks',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Content'),
      'Pick up Software Engineering textbook',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Buy textbooks'), findsOneWidget);

    final persisted = await storage.loadNotes();
    expect(persisted.length, 1);
    expect(persisted.first.title, 'Buy textbooks');

    await tester.enterText(find.byType(TextField), 'nonexistent');
    await tester.pumpAndSettle();
    expect(find.text('No matching notes'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Buy textbooks'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete note'));
    await tester.pumpAndSettle();
    expect(find.text('No notes yet'), findsOneWidget);
  });
}

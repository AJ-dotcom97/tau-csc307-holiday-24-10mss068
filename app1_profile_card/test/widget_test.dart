import 'package:app1_profile_card/main.dart';
import 'package:app1_profile_card/models/student_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders student details and toggles theme mode', (tester) async {
    await tester.pumpWidget(const ProfileCardApp());

    expect(find.text(defaultStudentProfile.fullName), findsOneWidget);
    expect(find.text(defaultStudentProfile.matricNumber), findsOneWidget);
    expect(find.text(defaultStudentProfile.department), findsOneWidget);
    expect(find.text(defaultStudentProfile.email), findsOneWidget);

    expect(find.byIcon(Icons.light_mode_rounded), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);
  });
}

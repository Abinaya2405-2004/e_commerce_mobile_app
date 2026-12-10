import 'package:e_commerce/features/presentation/widgets/password_requirements.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('password rules accept only passwords meeting all six requirements', () {
    expect(PasswordRules.errorFor('StrongPwd1!'), isNull);
    expect(PasswordRules.errorFor('Aa1!bcde'), isNull);
    expect(PasswordRules.errorFor('StrongPassword1234!!'), isNull);
    expect(PasswordRules.errorFor('short'), isNotNull);
    expect(PasswordRules.errorFor('lowercase1!'), isNotNull);
    expect(PasswordRules.errorFor('UPPERCASE1!'), isNotNull);
    expect(PasswordRules.errorFor('StrongPass!'), isNotNull);
    expect(PasswordRules.errorFor('StrongPass1'), isNotNull);
    expect(PasswordRules.errorFor('StrongPassword123456!'), isNotNull);
  });

  testWidgets('password requirements update their checkmarks as text changes', (
    tester,
  ) async {
    var password = '';
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: Column(
              children: [
                TextField(
                  onChanged: (value) => setState(() => password = value),
                ),
                PasswordRequirements(password: password),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.check_circle), findsNothing);
    await tester.enterText(find.byType(TextField), 'StrongPwd1!');
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle), findsNWidgets(6));
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:runner085/features/auth/presentation/pages/signup_page.dart';

void main() {
  testWidgets('cadastro recusa senha com menos de 8 caracteres',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: SignUpPage())),
    );
    final button = find.widgetWithText(FilledButton, 'Criar conta');
    const error = 'Mínimo de 8 caracteres';

    await tester.enterText(find.byType(TextFormField).at(2), '1234567');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();
    expect(find.text(error), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(2), '12345678');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();
    expect(find.text(error), findsNothing);
  });
}

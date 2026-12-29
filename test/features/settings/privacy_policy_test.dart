import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:runner085/core/data/repositories/fake_auth_repository.dart';
import 'package:runner085/core/providers/core_providers.dart';
import 'package:runner085/core/utils/constants.dart';
import 'package:runner085/features/auth/presentation/pages/signup_page.dart';
import 'package:runner085/features/settings/presentation/pages/settings_page.dart';

void main() {
  const channel = MethodChannel('plugins.flutter.io/url_launcher');
  final opened = <String>[];

  setUp(() {
    opened.clear();
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'launch') {
        opened.add((call.arguments as Map)['url'] as String);
      }
      return true;
    });
  });

  Future<void> openFrom(WidgetTester tester, Widget page, String label) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
        child: MaterialApp(home: page),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(label),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
    expect(opened, [AppConstants.privacyPolicyUrl]);
  }

  testWidgets('cadastro abre a política', (tester) async {
    await openFrom(
      tester,
      const SignUpPage(),
      'Ver a Política de Privacidade',
    );
  });

  testWidgets('configurações abre a política', (tester) async {
    await openFrom(tester, const SettingsPage(), 'Política de Privacidade');
  });
}

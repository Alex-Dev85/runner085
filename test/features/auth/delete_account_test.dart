import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:runner085/core/data/repositories/fake_auth_repository.dart';
import 'package:runner085/core/data/user_data/device_account_data.dart';
import 'package:runner085/core/data/user_data/legacy_device_data.dart';
import 'package:runner085/core/data/user_data/user_data_store.dart';
import 'package:runner085/core/domain/failures/app_failure.dart';
import 'package:runner085/core/providers/core_providers.dart';
import 'package:runner085/core/utils/result.dart';
import 'package:runner085/features/auth/presentation/widgets/delete_account_dialog.dart';

class _PasswordRepository extends FakeAuthRepository {
  final attempts = <String>[];

  @override
  Future<Result<void>> deleteAccount(String password) async {
    attempts.add(password);
    if (password != 'certa') {
      return Result.failure(const AppFailure.auth(message: 'Senha incorreta'));
    }
    return super.deleteAccount(password);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('apaga do aparelho só os dados da conta excluída', () async {
    SharedPreferences.setMockInitialValues({
      'onboarding_completed_ana': true,
      'onboarding_completed_bia': true,
      'theme_mode': 'dark',
      'zones_3km_test_seconds': 900,
    });
    final ana = LocalUserDataStore(uid: 'ana');
    final bia = LocalUserDataStore(uid: 'bia');
    for (final doc in userDataDocs) {
      await ana.write(doc, {'x': 1});
      await bia.write(doc, {'x': 2});
    }

    await clearDeviceAccountData('ana');

    for (final doc in userDataDocs) {
      expect(await ana.read(doc), isNull, reason: doc);
      expect(await bia.read(doc), {'x': 2}, reason: doc);
    }
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey('onboarding_completed_ana'), isFalse);
    expect(prefs.getBool('onboarding_completed_bia'), isTrue);
    expect(prefs.getString('theme_mode'), 'dark');
    expect(prefs.containsKey('zones_3km_test_seconds'), isFalse);
  });

  test('a lista de documentos bate com as regras e com a migração', () {
    final rules = File('firestore.rules').readAsStringSync();
    final list = RegExp(r'docId in \[([^\]]*)\]').firstMatch(rules)!.group(1)!;
    final inRules =
        RegExp("'([^']+)'").allMatches(list).map((m) => m.group(1)).toSet();
    expect(userDataDocs.toSet(), inRules);
    expect(userDataDocs.toSet(), LegacyDeviceData.keysByDoc.keys.toSet());
  });

  group('diálogo', () {
    late _PasswordRepository repository;
    bool? result;

    Future<void> open(WidgetTester tester) async {
      result = null;
      repository = _PasswordRepository();
      final login = repository.signInWithEmail('ana@runner085.test', 'x');
      await tester.pump(const Duration(seconds: 1));
      await login;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [authRepositoryProvider.overrideWithValue(repository)],
          child: MaterialApp(
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () async =>
                    result = await showDeleteAccountDialog(context),
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
    }

    testWidgets('sem senha não exclui', (tester) async {
      await open(tester);
      expect(find.textContaining('ana@runner085.test'), findsOneWidget);
      await tester.tap(find.text('Excluir'));
      await tester.pumpAndSettle();
      expect(find.text('Informe sua senha'), findsOneWidget);
      expect(repository.attempts, isEmpty);
    });

    testWidgets('senha errada mantém a conta; a certa exclui', (tester) async {
      await open(tester);
      await tester.enterText(find.byType(TextField), 'errada');
      await tester.tap(find.text('Excluir'));
      await tester.pumpAndSettle();
      expect(find.text('Senha incorreta'), findsOneWidget);
      expect(await repository.currentUser, isNotNull);

      await tester.enterText(find.byType(TextField), 'certa');
      await tester.tap(find.text('Excluir'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
      expect(await repository.currentUser, isNull);
    });

    testWidgets('cancelar não exclui', (tester) async {
      await open(tester);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(result, isFalse);
      expect(await repository.currentUser, isNotNull);
    });
  });
}

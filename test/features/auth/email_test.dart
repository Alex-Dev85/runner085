import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:runner085/core/data/repositories/fake_auth_repository.dart';
import 'package:runner085/core/domain/entities/email_status.dart';
import 'package:runner085/core/providers/core_providers.dart';
import 'package:runner085/core/utils/email_suggestion.dart';
import 'package:runner085/core/utils/extensions.dart';
import 'package:runner085/core/utils/result.dart';
import 'package:runner085/features/auth/presentation/widgets/change_email_dialog.dart';
import 'package:runner085/features/auth/presentation/widgets/email_suggestion.dart';
import 'package:runner085/features/auth/presentation/widgets/verify_email_card.dart';

class _Repository extends FakeAuthRepository {
  EmailStatus status = EmailStatus.unverified;
  int resent = 0;
  (String, String)? change;

  @override
  Future<EmailStatus> emailStatus() async => status;

  @override
  Future<Result<void>> sendEmailVerification() async {
    resent++;
    return Result.success(null);
  }

  @override
  Future<Result<void>> requestEmailChange(
    String newEmail,
    String password,
  ) async {
    change = (newEmail, password);
    return Result.success(null);
  }
}

void main() {
  test('sugere a correção só para domínios errados', () {
    expect(suggestEmailFix('ana@gmail.com.br'), 'ana@gmail.com');
    expect(suggestEmailFix(' Ana@GMIAL.com '), 'Ana@gmail.com');
    expect(suggestEmailFix('ana@hotmial.com'), 'ana@hotmail.com');
    for (final ok in [
      'ana@gmail.com',
      'ana@yahoo.com.br',
      'ana@ymail.com',
      'ana@empresa.com.br',
      'ana@',
      'ana',
      '',
    ]) {
      expect(suggestEmailFix(ok), isNull, reason: ok);
    }
  });

  test('formato aceita + e domínios longos', () {
    expect('ana+corrida@gmail.com'.isValidEmail, isTrue);
    expect('ana@clube.running'.isValidEmail, isTrue);
    expect('ana@gmail'.isValidEmail, isFalse);
    expect('ana gmail.com'.isValidEmail, isFalse);
  });

  testWidgets('um toque corrige o campo', (tester) async {
    final controller = TextEditingController(text: 'ana@gmail.com.br');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: EmailSuggestion(controller: controller)),
      ),
    );
    await tester.tap(find.text('Você quis dizer ana@gmail.com?'));
    await tester.pump();
    expect(controller.text, 'ana@gmail.com');
    expect(find.textContaining('Você quis dizer'), findsNothing);
  });

  Future<_Repository> pump(
    WidgetTester tester,
    String email, {
    EmailStatus status = EmailStatus.unverified,
  }) async {
    final repository = _Repository()..status = status;
    final login = repository.signInWithEmail(email, 'x');
    await tester.pump(const Duration(seconds: 1));
    await login;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Column(
                children: [
                  const VerifyEmailCard(),
                  TextButton(
                    onPressed: () => showChangeEmailDialog(context),
                    child: const Text('trocar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return repository;
  }

  testWidgets('lembrete reenvia o link', (tester) async {
    final repository = await pump(tester, 'ana@gmail.com');
    expect(find.text('Confirme seu e-mail'), findsOneWidget);
    await tester.tap(find.text('Reenviar link'));
    await tester.pumpAndSettle();
    expect(repository.resent, 1);
  });

  testWidgets('e-mail confirmado não mostra lembrete', (tester) async {
    await pump(tester, 'ana@gmail.com', status: EmailStatus.verified);
    expect(find.textContaining('seu e-mail'), findsNothing);
  });

  testWidgets('e-mail errado leva à troca já preenchida', (tester) async {
    final repository = await pump(tester, 'ana@gmail.com.br');
    await tester.tap(find.text('Corrigir e-mail'));
    await tester.pumpAndSettle();
    expect(find.text('ana@gmail.com'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).last, 'segredo');
    await tester.tap(find.text('Enviar link'));
    await tester.pumpAndSettle();
    expect(repository.change, ('ana@gmail.com', 'segredo'));
    expect(find.text('Confirme o novo e-mail'), findsOneWidget);
  });

  testWidgets('troca recusa o mesmo e-mail e senha vazia', (tester) async {
    final repository = await pump(tester, 'ana@gmail.com');
    await tester.tap(find.text('trocar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'ANA@gmail.com');
    await tester.tap(find.text('Enviar link'));
    await tester.pumpAndSettle();
    expect(find.text('Este já é o seu e-mail'), findsOneWidget);
    expect(find.text('Informe sua senha'), findsOneWidget);
    expect(repository.change, isNull);
  });

  testWidgets('domínio errado na troca pede confirmação', (tester) async {
    final repository = await pump(tester, 'ana@gmail.com');
    await tester.tap(find.text('trocar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'bia@gmial.com');
    await tester.enterText(find.byType(TextFormField).last, 'segredo');
    await tester.pump();
    await tester.tap(find.text('Enviar link'));
    await tester.pumpAndSettle();
    expect(repository.change, isNull);
    await tester.tap(find.text('Corrigir'));
    await tester.pumpAndSettle();
    expect(repository.change, ('bia@gmail.com', 'segredo'));
  });
}

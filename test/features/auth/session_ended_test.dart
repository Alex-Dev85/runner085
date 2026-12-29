import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:runner085/app/app.dart';
import 'package:runner085/core/data/repositories/fake_auth_repository.dart';
import 'package:runner085/core/data/user_data/user_data_store.dart';
import 'package:runner085/core/domain/entities/email_status.dart';
import 'package:runner085/core/providers/core_providers.dart';
import 'package:runner085/core/providers/user_data_providers.dart';
import 'package:runner085/features/auth/presentation/pages/login_page.dart';
import 'package:runner085/features/auth/presentation/providers/auth_provider.dart';
import 'package:runner085/features/home/presentation/pages/home_page.dart';

class _Repository extends FakeAuthRepository {
  EmailStatus status = EmailStatus.verified;

  @override
  Future<EmailStatus> emailStatus() async => status;
}

void main() {
  late _Repository repository;

  Future<ProviderContainer> openHome(WidgetTester tester) async {
    repository = _Repository();
    final login = repository.signInWithEmail('ana@runner085.test', 'x');
    await tester.pump(const Duration(seconds: 1));
    final user = (await login).dataOrNull!;
    SharedPreferences.setMockInitialValues({
      'onboarding_completed_${user.id}': true,
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(repository),
          userDataStoreProvider.overrideWithValue(InMemoryUserDataStore()),
        ],
        child: const RunnerApp(),
      ),
    );
    await tester.pump(const Duration(seconds: 3)); // splash
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
    return ProviderScope.containerOf(tester.element(find.byType(HomePage)));
  }

  testWidgets('sessão encerrada pelo Firebase leva ao login com aviso',
      (tester) async {
    await openHome(tester);
    await repository.signOut(); // sem passar pelo app, como faz o SDK
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.textContaining('Entre novamente'), findsOneWidget);
  });

  testWidgets('sessão expirada ao voltar para o app leva ao login',
      (tester) async {
    await openHome(tester);
    repository.status = EmailStatus.sessionExpired;
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('Início sem conta avisa e leva ao login', (tester) async {
    final container = await openHome(tester);
    expect(find.text('Você está desconectado'), findsNothing);
    // Sair pelo notifier não navega (quem navega é a tela do perfil).
    await container.read(authNotifierProvider.notifier).signOut();
    await tester.pumpAndSettle();
    expect(find.text('Você está desconectado'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('sair pelo app não mostra o aviso', (tester) async {
    final container = await openHome(tester);
    await container.read(authNotifierProvider.notifier).signOut();
    await tester.pumpAndSettle();
    expect(find.textContaining('Entre novamente'), findsNothing);
  });
}

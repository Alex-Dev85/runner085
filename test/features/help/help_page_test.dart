import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:runner085/core/utils/constants.dart';
import 'package:runner085/features/help/data/feedback_repository.dart';
import 'package:runner085/features/help/domain/faq.dart';
import 'package:runner085/features/help/domain/feedback_report.dart';
import 'package:runner085/features/help/presentation/pages/help_page.dart';
import 'package:runner085/features/help/presentation/providers/help_providers.dart';

class _FakeRepository implements FeedbackRepository {
  final sent = <FeedbackReport>[];
  FeedbackOutcome outcome = FeedbackOutcome.sent;
  bool fail = false;

  @override
  Future<FeedbackOutcome> send(FeedbackReport report) async {
    if (fail) throw Exception('recusado');
    sent.add(report);
    return outcome;
  }
}

void main() {
  late _FakeRepository repository;

  setUp(() => repository = _FakeRepository());

  Future<void> pumpHelp(WidgetTester tester) => tester.pumpWidget(
        ProviderScope(
          overrides: [
            feedbackRepositoryProvider.overrideWithValue(repository),
            deviceDetailsProvider.overrideWith(
              (ref) async => const DeviceDetails(
                appVersion: '1.0.0+1',
                device: 'Marca Modelo',
                system: 'Android 16',
              ),
            ),
          ],
          child: const MaterialApp(home: HelpPage()),
        ),
      );

  Future<void> fillAndSend(
    WidgetTester tester,
    String option,
    String text,
  ) async {
    await tester.tap(find.text(option));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), text);
    await tester.tap(find.text('Enviar'));
    await tester.pumpAndSettle();
  }

  testWidgets('mostra o e-mail de suporte', (tester) async {
    await pumpHelp(tester);
    expect(find.text('Escrever por e-mail'), findsOneWidget);
    expect(find.text(AppConstants.supportEmail), findsOneWidget);
  });

  testWidgets('pergunta abre a resposta', (tester) async {
    await pumpHelp(tester);
    final item = faqSections.first.items.first;
    expect(find.text(item.answer), findsNothing);
    await tester.tap(find.text(item.question));
    await tester.pumpAndSettle();
    expect(find.text(item.answer), findsOneWidget);
  });

  testWidgets('problema vai com os dados do aparelho', (tester) async {
    await pumpHelp(tester);
    await fillAndSend(
      tester,
      'Reportar um problema',
      '  O calendário não abre  ',
    );
    expect(repository.sent.single.toJson(), {
      'type': 'problem',
      'message': 'O calendário não abre',
      'appVersion': '1.0.0+1',
      'device': 'Marca Modelo',
      'system': 'Android 16',
    });
    expect(find.text('Mensagem enviada. Obrigado!'), findsOneWidget);
  });

  testWidgets('sugestão vai sem os dados do aparelho', (tester) async {
    await pumpHelp(tester);
    await fillAndSend(tester, 'Enviar sugestão', 'Quero um modo com GPS');
    expect(repository.sent.single.toJson(), {
      'type': 'suggestion',
      'message': 'Quero um modo com GPS',
    });
  });

  testWidgets('sem conexão avisa que será enviado depois', (tester) async {
    repository.outcome = FeedbackOutcome.queued;
    await pumpHelp(tester);
    await fillAndSend(tester, 'Enviar sugestão', 'Quero um modo com GPS');
    expect(find.textContaining('Sem conexão'), findsOneWidget);
  });

  testWidgets('texto curto não é enviado', (tester) async {
    await pumpHelp(tester);
    await fillAndSend(tester, 'Enviar sugestão', 'oi');
    expect(repository.sent, isEmpty);
    expect(find.textContaining('pelo menos'), findsOneWidget);
  });

  testWidgets('falha mantém o texto para tentar de novo', (tester) async {
    repository.fail = true;
    await pumpHelp(tester);
    await fillAndSend(tester, 'Enviar sugestão', 'Quero um modo com GPS');
    expect(find.textContaining('Não foi possível enviar'), findsOneWidget);
    expect(find.text('Quero um modo com GPS'), findsOneWidget);

    repository.fail = false;
    await tester.tap(find.text('Enviar'));
    await tester.pumpAndSettle();
    expect(repository.sent, hasLength(1));
  });
}

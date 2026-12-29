import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:runner085/core/utils/constants.dart';
import 'package:runner085/core/utils/extensions.dart';
import 'package:runner085/features/help/data/feedback_repository.dart';
import 'package:runner085/features/help/domain/faq.dart';
import 'package:runner085/features/help/domain/feedback_report.dart';
import 'package:runner085/features/help/presentation/widgets/feedback_sheet.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajuda')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            const _SectionTitle('Fale com a gente'),
            ListTile(
              leading: const Icon(Icons.bug_report_outlined),
              title: const Text('Reportar um problema'),
              subtitle: const Text('Algo não funcionou como deveria'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _openFeedback(context, FeedbackType.problem),
            ),
            ListTile(
              leading: const Icon(Icons.lightbulb_outline),
              title: const Text('Enviar sugestão'),
              subtitle: const Text('Conte o que deixaria o app melhor'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _openFeedback(context, FeedbackType.suggestion),
            ),
            // Só aparece quando houver um endereço de suporte definido.
            if (AppConstants.supportEmail.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.mail_outline),
                title: const Text('Escrever por e-mail'),
                subtitle: const Text(AppConstants.supportEmail),
                trailing: const Icon(Icons.open_in_new),
                onTap: () => _openEmail(context),
              ),
            const Divider(height: 32),
            const _SectionTitle('Perguntas frequentes'),
            for (final section in faqSections) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Text(
                  section.title,
                  style: context.textTheme.labelLarge?.copyWith(
                    color: context.colorScheme.primary,
                  ),
                ),
              ),
              for (final item in section.items)
                ExpansionTile(
                  title: Text(item.question),
                  shape: const Border(),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text(item.answer)],
                ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _openFeedback(BuildContext context, FeedbackType type) async {
    final outcome = await showFeedbackSheet(context, type);
    if (outcome == null || !context.mounted) return;
    context.showSnackBar(
      switch (outcome) {
        FeedbackOutcome.sent => 'Mensagem enviada. Obrigado!',
        FeedbackOutcome.queued =>
          'Sem conexão: a mensagem será enviada quando a internet voltar.',
      },
    );
  }

  Future<void> _openEmail(BuildContext context) async {
    final uri = Uri.parse(
      'mailto:${AppConstants.supportEmail}'
      '?subject=${Uri.encodeComponent('Ajuda ${AppConstants.appName}')}',
    );
    var opened = false;
    try {
      opened = await launchUrl(uri);
    } catch (e) {
      debugPrint('Falha ao abrir o e-mail: $e');
    }
    if (!opened && context.mounted) {
      context.showSnackBar(
        'Nenhum app de e-mail encontrado. Escreva para '
        '${AppConstants.supportEmail}.',
        isError: true,
      );
    }
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        text,
        style: context.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

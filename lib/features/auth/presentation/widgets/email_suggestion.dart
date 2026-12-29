import 'package:flutter/material.dart';

import 'package:runner085/core/utils/email_suggestion.dart';

/// Aviso abaixo do campo de e-mail quando o domínio parece errado. Um toque
/// corrige o texto.
class EmailSuggestion extends StatelessWidget {
  final TextEditingController controller;

  const EmailSuggestion({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final suggestion = suggestEmailFix(value.text);
        if (suggestion == null) return const SizedBox.shrink();
        return Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => controller.text = suggestion,
            icon: const Icon(Icons.auto_fix_high, size: 18),
            label: Text('Você quis dizer $suggestion?'),
          ),
        );
      },
    );
  }
}

/// Última checagem antes de enviar o formulário. Se o domínio parecer errado,
/// pergunta e devolve o endereço escolhido; null se o usuário fechar o aviso.
Future<String?> confirmEmail(
  BuildContext context,
  TextEditingController controller,
) async {
  final typed = controller.text.trim();
  final suggestion = suggestEmailFix(typed);
  if (suggestion == null) return typed;

  final chosen = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Confira seu e-mail'),
      content: Text(
        'Você digitou $typed. O correto não seria $suggestion?\n\n'
        'Com o e-mail errado, não dá para recuperar a senha.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(typed),
          child: const Text('Manter como está'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(suggestion),
          child: const Text('Corrigir'),
        ),
      ],
    ),
  );
  if (chosen != null) controller.text = chosen;
  return chosen;
}

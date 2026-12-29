import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:runner085/core/domain/entities/email_status.dart';
import 'package:runner085/core/utils/email_suggestion.dart';
import 'package:runner085/core/utils/extensions.dart';
import 'package:runner085/features/auth/presentation/providers/auth_provider.dart';
import 'package:runner085/features/auth/presentation/widgets/change_email_dialog.dart';

/// Lembrete no Início enquanto o e-mail não for confirmado. Não bloqueia o
/// uso; some sozinho quando o usuário volta ao app depois de abrir o link.
class VerifyEmailCard extends ConsumerStatefulWidget {
  const VerifyEmailCard({super.key});

  @override
  ConsumerState<VerifyEmailCard> createState() => _VerifyEmailCardState();
}

class _VerifyEmailCardState extends ConsumerState<VerifyEmailCard> {
  bool _sending = false;

  Future<void> _resend() async {
    setState(() => _sending = true);
    final result =
        await ref.read(authNotifierProvider.notifier).sendEmailVerification();
    if (!mounted) return;
    setState(() => _sending = false);
    context.showSnackBar(
      result.failureOrNull?.message ??
          'Link enviado. Se não encontrar, olhe também o spam.',
      isError: result.isFailure,
    );
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(emailStatusProvider).valueOrNull;
    final email = ref.watch(currentUserProvider)?.email;
    if (status != EmailStatus.unverified || email == null) {
      return const SizedBox.shrink();
    }
    final looksWrong = suggestEmailFix(email) != null;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.mark_email_unread_outlined,
                  color: context.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    looksWrong ? 'Confira seu e-mail' : 'Confirme seu e-mail',
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              looksWrong
                  ? '$email parece ter um erro de digitação. Corrija para '
                      'conseguir recuperar sua senha se precisar.'
                  : 'Abra o link enviado para $email. Assim você consegue '
                      'recuperar sua senha se precisar.',
            ),
            Align(
              alignment: Alignment.centerRight,
              child: looksWrong
                  ? TextButton(
                      onPressed: () => showChangeEmailDialog(context),
                      child: const Text('Corrigir e-mail'),
                    )
                  : TextButton(
                      onPressed: _sending ? null : _resend,
                      child: const Text('Reenviar link'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

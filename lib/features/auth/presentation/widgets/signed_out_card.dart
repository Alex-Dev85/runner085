import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:runner085/app/router/app_routes.dart';
import 'package:runner085/core/utils/extensions.dart';
import 'package:runner085/features/auth/presentation/providers/auth_provider.dart';

/// Aviso no Início quando não há conta conectada. Normalmente o app já leva
/// ao login; isto cobre qualquer caso em que a tela continue aberta.
class SignedOutCard extends ConsumerWidget {
  const SignedOutCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    // Enquanto o login é verificado ainda não se sabe se há conta.
    if (!auth.hasValue || auth.value != null) return const SizedBox.shrink();

    final scheme = context.colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: scheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.no_accounts_outlined, color: scheme.onErrorContainer),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Você está desconectado',
                    style: context.textTheme.titleMedium?.copyWith(
                      color: scheme.onErrorContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Entre na sua conta para ver seu plano e seu progresso. Sem '
              'isso, nada do que você fizer aqui será salvo.',
              style: TextStyle(color: scheme.onErrorContainer),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => context.go(AppRoutes.login),
              child: const Text('Entrar'),
            ),
          ],
        ),
      ),
    );
  }
}

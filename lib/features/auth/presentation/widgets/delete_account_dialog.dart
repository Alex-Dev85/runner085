import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:runner085/core/utils/extensions.dart';
import 'package:runner085/features/auth/presentation/providers/auth_provider.dart';

/// Pede a senha e exclui a conta. Retorna true se a conta foi excluída.
Future<bool> showDeleteAccountDialog(BuildContext context) async {
  final deleted = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const _DeleteAccountDialog(),
  );
  return deleted ?? false;
}

class _DeleteAccountDialog extends ConsumerStatefulWidget {
  const _DeleteAccountDialog();

  @override
  ConsumerState<_DeleteAccountDialog> createState() =>
      _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends ConsumerState<_DeleteAccountDialog> {
  final _controller = TextEditingController();
  bool _deleting = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    if (_controller.text.isEmpty) {
      setState(() => _error = 'Informe sua senha');
      return;
    }
    setState(() {
      _deleting = true;
      _error = null;
    });
    final result = await ref
        .read(authNotifierProvider.notifier)
        .deleteAccount(_controller.text);
    if (!mounted) return;
    result.when(
      success: (_) => Navigator.of(context).pop(true),
      failure: (failure) => setState(() {
        _deleting = false;
        _error = failure.message;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final email = ref.watch(currentUserProvider)?.email;

    return PopScope(
      // Não dá para sair no meio da exclusão.
      canPop: !_deleting,
      child: AlertDialog(
        scrollable: true,
        icon: Icon(Icons.warning_amber_rounded, color: scheme.error),
        title: const Text('Excluir conta?'),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Seu login, plano, progresso, zonas, preferências e mensagens '
              'enviadas pela Ajuda serão apagados. Não é possível desfazer.',
            ),
            if (email != null && email.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('Conta: $email', style: context.textTheme.labelLarge),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              enabled: !_deleting,
              obscureText: _obscure,
              autofillHints: const [AutofillHints.password],
              onSubmitted: (_) => _delete(),
              decoration: InputDecoration(
                labelText: 'Sua senha',
                errorText: _error,
                errorMaxLines: 3,
                suffixIcon: IconButton(
                  tooltip: _obscure ? 'Mostrar senha' : 'Ocultar senha',
                  icon: Icon(
                    _obscure ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed:
                _deleting ? null : () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: _deleting ? null : _delete,
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            child: _deleting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Excluir'),
          ),
        ],
      ),
    );
  }
}

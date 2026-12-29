import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:runner085/core/utils/email_suggestion.dart';
import 'package:runner085/core/utils/extensions.dart';
import 'package:runner085/features/auth/presentation/providers/auth_provider.dart';
import 'package:runner085/features/auth/presentation/widgets/email_suggestion.dart';

/// Pede o novo e-mail e a senha e envia o link de confirmação. O e-mail só
/// muda quando o usuário abre o link.
Future<void> showChangeEmailDialog(BuildContext context) => showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _ChangeEmailDialog(),
    );

class _ChangeEmailDialog extends ConsumerStatefulWidget {
  const _ChangeEmailDialog();

  @override
  ConsumerState<_ChangeEmailDialog> createState() => _ChangeEmailDialogState();
}

class _ChangeEmailDialogState extends ConsumerState<_ChangeEmailDialog> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  late final TextEditingController _emailController;
  bool _sending = false;
  bool _obscure = true;
  String? _error;
  String? _sentTo;

  String get _currentEmail => ref.read(currentUserProvider)?.email ?? '';

  @override
  void initState() {
    super.initState();
    // Se o e-mail atual parece errado, já sugere o corrigido.
    _emailController =
        TextEditingController(text: suggestEmailFix(_currentEmail));
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    final email = await confirmEmail(context, _emailController);
    if (email == null || !mounted) return;

    setState(() {
      _sending = true;
      _error = null;
    });
    final result = await ref
        .read(authNotifierProvider.notifier)
        .requestEmailChange(email, _passwordController.text);
    if (!mounted) return;
    setState(() {
      _sending = false;
      result.when(
        success: (_) => _sentTo = email,
        failure: (failure) => _error = failure.message,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final sentTo = _sentTo;
    if (sentTo != null) {
      return AlertDialog(
        scrollable: true,
        icon: const Icon(Icons.mark_email_read_outlined),
        title: const Text('Confirme o novo e-mail'),
        content: Text(
          'Enviamos um link para $sentTo. Abra-o para concluir a troca e '
          'depois entre no app com o novo e-mail e a mesma senha.\n\n'
          'Seu plano e seu progresso continuam na conta. Se não encontrar a '
          'mensagem, olhe também o spam.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Entendi'),
          ),
        ],
      );
    }

    return PopScope(
      canPop: !_sending,
      child: AlertDialog(
        scrollable: true,
        title: const Text('Trocar e-mail'),
        content: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Atual: $_currentEmail'),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                enabled: !_sending,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                decoration: const InputDecoration(labelText: 'Novo e-mail'),
                validator: (value) {
                  final email = value?.trim() ?? '';
                  if (email.isEmpty) return 'Informe o novo e-mail';
                  if (!email.isValidEmail) return 'E-mail inválido';
                  if (email.toLowerCase() == _currentEmail.toLowerCase()) {
                    return 'Este já é o seu e-mail';
                  }
                  return null;
                },
              ),
              EmailSuggestion(controller: _emailController),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                enabled: !_sending,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: 'Sua senha',
                  suffixIcon: IconButton(
                    tooltip: _obscure ? 'Mostrar senha' : 'Ocultar senha',
                    icon: Icon(
                      _obscure ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                validator: (value) =>
                    (value ?? '').isEmpty ? 'Informe sua senha' : null,
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(color: context.colorScheme.error),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _sending ? null : () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: _sending ? null : _send,
            child: _sending
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Enviar link'),
          ),
        ],
      ),
    );
  }
}

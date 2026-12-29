import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:runner085/core/utils/extensions.dart';
import 'package:runner085/features/help/data/feedback_repository.dart';
import 'package:runner085/features/help/domain/feedback_report.dart';
import 'package:runner085/features/help/presentation/providers/help_providers.dart';

/// Abre o formulário. Retorna null se o usuário fechar sem enviar.
Future<FeedbackOutcome?> showFeedbackSheet(
  BuildContext context,
  FeedbackType type,
) {
  return showModalBottomSheet<FeedbackOutcome>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => FeedbackSheet(type: type),
  );
}

class FeedbackSheet extends ConsumerStatefulWidget {
  final FeedbackType type;

  const FeedbackSheet({super.key, required this.type});

  @override
  ConsumerState<FeedbackSheet> createState() => _FeedbackSheetState();
}

class _FeedbackSheetState extends ConsumerState<FeedbackSheet> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  bool _sending = false;
  String? _error;

  bool get _isProblem => widget.type == FeedbackType.problem;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final repository = ref.read(feedbackRepositoryProvider);
      if (repository == null) throw StateError('Usuário não autenticado');
      final details =
          _isProblem ? await ref.read(deviceDetailsProvider.future) : null;
      final outcome = await repository.send(
        FeedbackReport(
          type: widget.type,
          message: _controller.text.trim(),
          details: details,
        ),
      );
      if (mounted) Navigator.of(context).pop(outcome);
    } catch (e) {
      debugPrint('Falha ao enviar feedback: $e');
      // O texto digitado continua no campo para tentar de novo.
      if (mounted) {
        setState(() {
          _sending = false;
          _error = 'Não foi possível enviar. Tente novamente.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final muted = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );
    final details =
        _isProblem ? ref.watch(deviceDetailsProvider).valueOrNull : null;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _isProblem ? 'Reportar um problema' : 'Enviar sugestão',
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _controller,
              enabled: !_sending,
              autofocus: true,
              minLines: 4,
              maxLines: 8,
              maxLength: FeedbackReport.maxLength,
              textCapitalization: TextCapitalization.sentences,
              validator: FeedbackReport.validateMessage,
              decoration: InputDecoration(
                hintText: _isProblem
                    ? 'O que aconteceu? Em qual tela você estava?'
                    : 'O que deixaria o app melhor para você?',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'A mensagem é enviada com a identificação da sua conta.',
              style: muted,
            ),
            if (details != null)
              Text(
                'Também enviamos: app ${details.appVersion}, '
                '${details.device}, ${details.system}.',
                style: muted,
              ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: context.colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _sending ? null : _send,
              child: _sending
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Enviar'),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:runner085/app/providers/theme_provider.dart';
import 'package:runner085/app/router/app_router.dart';
import 'package:runner085/app/router/app_routes.dart';
import 'package:runner085/app/theme/app_theme.dart';
import 'package:runner085/core/domain/entities/email_status.dart';
import 'package:runner085/core/providers/core_providers.dart';
import 'package:runner085/core/services/notification_service.dart';
import 'package:runner085/core/utils/extensions.dart';
import 'package:runner085/features/auth/presentation/providers/auth_provider.dart';
import 'package:runner085/features/notifications/presentation/providers/notification_settings_provider.dart';
import 'package:runner085/features/plans/presentation/providers/active_plan_provider.dart';
import 'package:runner085/features/progress/presentation/providers/training_streak_provider.dart';

class RunnerApp extends ConsumerWidget {
  const RunnerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Runner085',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
      builder: (context, child) => _AppLifecycleObserver(child: child!),
    );
  }
}

/// Observa o ciclo de vida do app para reagendar notificações
/// quando o app volta ao foreground.
class _AppLifecycleObserver extends ConsumerStatefulWidget {
  final Widget child;

  const _AppLifecycleObserver({required this.child});

  @override
  ConsumerState<_AppLifecycleObserver> createState() =>
      _AppLifecycleObserverState();
}

class _AppLifecycleObserverState extends ConsumerState<_AppLifecycleObserver>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // O usuário pode estar voltando do link de confirmação de e-mail.
      ref.invalidate(emailStatusProvider);
      // O dia pode ter virado com o app em segundo plano.
      ref.invalidate(trainingStreakProvider);
    }
    if (state == AppLifecycleState.resumed && !kIsWeb) {
      _onAppResumed();
    }
  }

  void _onAppResumed() {
    final settings = ref.read(notificationSettingsProvider).valueOrNull;
    if (settings == null || !settings.enabled) return;

    final activePlan = ref.read(activePlanProvider).valueOrNull;
    if (activePlan == null) return;

    final todayWorkout = activePlan.workoutForDate(DateTime.now());
    final body = todayWorkout != null
        ? 'Hoje: ${todayWorkout.title} — ${todayWorkout.durationMinutes} min 💪'
        : 'Não perca seu treino de hoje!';

    // Reagenda para garantir que o body está atualizado.
    NotificationService.instance.scheduleDailyReminder(
      hour: settings.hour,
      minute: settings.minute,
      body: body,
    );
  }

  /// O Firebase encerrou a sessão (troca de e-mail ou de senha, conta
  /// removida). Sem isto o app continuaria aberto sem conta, com tudo zerado
  /// e sem salvar nada. Quando é o usuário que sai, a própria tela navega.
  void _onSessionEnded() {
    if (ref.read(authNotifierProvider.notifier).endedByUser) return;
    ref.read(appRouterProvider).go(AppRoutes.login);
    context.showSnackBar(
      'Entre novamente. Se você trocou o e-mail, use o novo.',
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authStateProvider, (previous, next) {
      final hadUser = previous?.valueOrNull != null;
      if (hadUser && next.hasValue && next.value == null) _onSessionEnded();
    });
    // Em geral o SDK já sai sozinho quando a sessão expira; se não sair, a
    // saída aqui dispara o aviso acima.
    ref.listen(emailStatusProvider, (_, next) {
      if (!next.isLoading && next.valueOrNull == EmailStatus.sessionExpired) {
        ref.read(authRepositoryProvider).signOut();
      }
    });
    // Mantém o lembrete sempre carregado: ao abrir o app e a cada troca de
    // conta ele reagenda (ou cancela) o alarme conforme a conta atual.
    ref.watch(notificationSettingsProvider);
    return widget.child;
  }
}

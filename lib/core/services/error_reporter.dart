import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Envia os erros do app ao Firebase Crashlytics.
///
/// Só na versão de release em Android e iOS: erros de desenvolvimento, de
/// testes e do modo demo ficam no console. Nunca informe aqui dados do
/// usuário (nome, e-mail, uid, treinos): a política de privacidade promete
/// que os relatórios não os incluem.
class ErrorReporter {
  ErrorReporter._();

  static bool _enabled = false;

  /// Chamar depois de `Firebase.initializeApp`.
  static Future<void> initialize() async {
    final supported = !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    if (!supported) return;
    try {
      // A escolha fica gravada no aparelho, por isso também desliga.
      await FirebaseCrashlytics.instance
          .setCrashlyticsCollectionEnabled(kReleaseMode);
      _enabled = kReleaseMode;
    } catch (e) {
      // Sem relatório de erros o app funciona normalmente.
      debugPrint('Crashlytics indisponível: $e');
    }
  }

  /// [fatal]: erro que ninguém tratou. Os demais são falhas que o app
  /// contornou, mas que vale conhecer.
  static void record(
    Object error,
    StackTrace? stack, {
    String? reason,
    bool fatal = false,
  }) {
    if (!_enabled) return;
    unawaited(
      FirebaseCrashlytics.instance
          .recordError(error, stack, reason: reason, fatal: fatal)
          .catchError((Object _) {}),
    );
  }
}

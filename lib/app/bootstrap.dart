import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:logger/logger.dart';

import 'package:runner085/app/config/environment.dart';
import 'package:runner085/app/config/firebase_options_dev.dart' as dev;
import 'package:runner085/app/config/firebase_options_prod.dart' as prod;
import 'package:runner085/core/services/error_reporter.dart';
import 'package:runner085/core/services/notification_service.dart';

final logger = Logger(
  printer: PrettyPrinter(
    methodCount: 2,
    errorMethodCount: 8,
    lineLength: 120,
    colors: true,
    printEmojis: true,
  ),
);

class AppBootstrap {
  /// Quando true, o app não inicializa o Firebase e usa um login falso em
  /// memória, para validar a UI sem backend.
  ///
  /// Desligado por padrão: qualquer build (inclusive de release) usa o
  /// Firebase de verdade. Para testar a interface sem backend:
  /// `flutter run --dart-define=DEMO_MODE=true`.
  static const bool demoMode =
      bool.fromEnvironment('DEMO_MODE', defaultValue: false);

  static late Environment _environment;

  static Environment get environment => _environment;

  static Future<void> initialize(Environment env) async {
    _environment = env;

    // Antes de tudo, para pegar também os erros da própria inicialização.
    _setupErrorHandling();

    // Lock orientation to portrait
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // Initialize Firebase (skipped in demo mode)
    if (!demoMode) {
      await _initializeFirebase(env);
    } else {
      logger.w('App rodando em DEMO MODE — Firebase desabilitado');
    }

    // Inicializa o serviço de notificações (não-web).
    if (!kIsWeb) {
      await NotificationService.instance.initialize();
    }
  }

  static Future<void> _initializeFirebase(Environment env) async {
    final options = switch (env) {
      Environment.dev => dev.DefaultFirebaseOptions.currentPlatform,
      Environment.prod => prod.DefaultFirebaseOptions.currentPlatform,
    };

    await Firebase.initializeApp(options: options);
    await ErrorReporter.initialize();

    // Cache offline do Firestore: dados do usuário abrem na hora e
    // escritas feitas sem conexão sincronizam depois. No Android/iOS já vem
    // ligado; na web precisa ser ativado.
    if (kIsWeb) {
      FirebaseFirestore.instance.settings =
          const Settings(persistenceEnabled: true);
    }
  }

  static void _setupErrorHandling() {
    FlutterError.onError = (details) {
      logger.e(
        'Flutter Error',
        error: details.exception,
        stackTrace: details.stack,
      );
      ErrorReporter.record(
        details.exception,
        details.stack,
        reason: details.context?.toDescription(),
        fatal: true,
      );
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      logger.e(
        'Platform Error',
        error: error,
        stackTrace: stack,
      );
      ErrorReporter.record(error, stack, fatal: true);
      return true;
    };
  }
}

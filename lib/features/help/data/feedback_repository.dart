import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:runner085/features/help/domain/feedback_report.dart';

enum FeedbackOutcome {
  /// Confirmado pelo servidor.
  sent,

  /// Sem resposta do servidor: está na fila do Firestore e segue quando a
  /// conexão voltar.
  queued,
}

abstract class FeedbackRepository {
  /// Lança exceção se o envio for recusado.
  Future<FeedbackOutcome> send(FeedbackReport report);
}

/// Firestore: `feedback/{id}`. O app cria aqui e só apaga ao excluir a conta;
/// a leitura é pelo console.
class FirestoreFeedbackRepository implements FeedbackRepository {
  static const _serverAckTimeout = Duration(seconds: 6);

  final FirebaseFirestore _firestore;
  final String uid;

  FirestoreFeedbackRepository({
    required this.uid,
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<FeedbackOutcome> send(FeedbackReport report) async {
    final op = _firestore.collection('feedback').add({
      ...report.toJson(),
      'uid': uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
    try {
      await op.timeout(_serverAckTimeout);
      return FeedbackOutcome.sent;
    } on TimeoutException {
      return FeedbackOutcome.queued;
    }
  }
}

/// Modo demo: não há servidor, só registra no console.
class DemoFeedbackRepository implements FeedbackRepository {
  @override
  Future<FeedbackOutcome> send(FeedbackReport report) async {
    debugPrint('Feedback (demo, não enviado): ${report.toJson()}');
    return FeedbackOutcome.sent;
  }
}

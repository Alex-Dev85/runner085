import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:runner085/core/data/user_data/user_data_store.dart';
import 'package:runner085/core/domain/failures/app_failure.dart';
import 'package:runner085/core/utils/constants.dart';
import 'package:runner085/core/utils/result.dart';

class FirestoreDatasource {
  final FirebaseFirestore _firestore;

  FirestoreDatasource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // Users
  CollectionReference<Map<String, dynamic>> get usersRef =>
      _firestore.collection(AppConstants.usersCollection);

  // Training Plans
  CollectionReference<Map<String, dynamic>> get plansRef =>
      _firestore.collection(AppConstants.plansCollection);

  // User Progress
  CollectionReference<Map<String, dynamic>> get progressRef =>
      _firestore.collection(AppConstants.progressCollection);

  Future<Result<Map<String, dynamic>>> getDocument(
    CollectionReference<Map<String, dynamic>> collection,
    String docId,
  ) async {
    try {
      final doc = await collection.doc(docId).get();
      if (!doc.exists || doc.data() == null) {
        return Result.failure(
          const AppFailure.server(message: 'Documento não encontrado'),
        );
      }
      return Result.success(doc.data()!);
    } on FirebaseException catch (e) {
      return Result.failure(
        AppFailure.server(message: e.message ?? 'Erro no Firestore'),
      );
    } catch (e) {
      return Result.failure(
        AppFailure.unknown(message: e.toString()),
      );
    }
  }

  Future<Result<List<Map<String, dynamic>>>> getCollection(
    CollectionReference<Map<String, dynamic>> collection, {
    Query<Map<String, dynamic>> Function(
      CollectionReference<Map<String, dynamic>>,
    )? queryBuilder,
  }) async {
    try {
      final Query<Map<String, dynamic>> query =
          queryBuilder?.call(collection) ?? collection;
      final snapshot = await query.get();
      final docs = snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
      return Result.success(docs);
    } on FirebaseException catch (e) {
      return Result.failure(
        AppFailure.server(message: e.message ?? 'Erro no Firestore'),
      );
    } catch (e) {
      return Result.failure(
        AppFailure.unknown(message: e.toString()),
      );
    }
  }

  Future<Result<void>> setDocument(
    CollectionReference<Map<String, dynamic>> collection,
    String docId,
    Map<String, dynamic> data,
  ) async {
    try {
      await collection.doc(docId).set(data, SetOptions(merge: true));
      return Result.success(null);
    } on FirebaseException catch (e) {
      return Result.failure(
        AppFailure.server(message: e.message ?? 'Erro ao salvar'),
      );
    } catch (e) {
      return Result.failure(
        AppFailure.unknown(message: e.toString()),
      );
    }
  }

  /// Apaga tudo que pertence ao usuário: mensagens da Ajuda, documentos em
  /// `users/{uid}/data` e o próprio `users/{uid}`.
  ///
  /// Só retorna sucesso com a confirmação do servidor.
  Future<Result<void>> deleteUserData(String uid) async {
    const timeout = Duration(seconds: 20);
    const maxBatchSize = 400; // o limite do Firestore é 500
    try {
      final feedback = await _firestore
          .collection('feedback')
          .where('uid', isEqualTo: uid)
          .get(const GetOptions(source: Source.server))
          .timeout(timeout);

      final user = usersRef.doc(uid);
      final refs = [
        for (final doc in feedback.docs) doc.reference,
        for (final doc in userDataDocs) user.collection('data').doc(doc),
        user,
      ];
      for (var start = 0; start < refs.length; start += maxBatchSize) {
        final batch = _firestore.batch();
        refs.skip(start).take(maxBatchSize).forEach(batch.delete);
        await batch.commit().timeout(timeout);
      }
      return Result.success(null);
    } on TimeoutException {
      return Result.failure(const AppFailure.network());
    } on FirebaseException catch (e) {
      return Result.failure(
        e.code == 'unavailable'
            ? const AppFailure.network()
            : AppFailure.server(message: 'Erro ao apagar os dados: ${e.code}'),
      );
    } catch (e) {
      return Result.failure(
        AppFailure.unknown(message: e.toString()),
      );
    }
  }

  /// Apaga a cópia offline do Firestore neste aparelho. O SDK só permite isso
  /// com o banco encerrado; ele reabre sozinho no próximo uso.
  Future<void> clearLocalCache() async {
    try {
      await _firestore.terminate();
      await _firestore.clearPersistence();
    } catch (e) {
      // A conta já foi excluída no servidor: não há o que desfazer.
      debugPrint('Falha ao limpar a cópia local: $e');
    }
  }

  Future<Result<void>> updateDocument(
    CollectionReference<Map<String, dynamic>> collection,
    String docId,
    Map<String, dynamic> data,
  ) async {
    try {
      await collection.doc(docId).update(data);
      return Result.success(null);
    } on FirebaseException catch (e) {
      return Result.failure(
        AppFailure.server(message: e.message ?? 'Erro ao atualizar'),
      );
    } catch (e) {
      return Result.failure(
        AppFailure.unknown(message: e.toString()),
      );
    }
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> watchDocument(
    CollectionReference<Map<String, dynamic>> collection,
    String docId,
  ) {
    return collection.doc(docId).snapshots();
  }
}

import 'package:firebase_auth/firebase_auth.dart';

import 'package:runner085/core/domain/entities/email_status.dart';
import 'package:runner085/core/domain/failures/app_failure.dart';
import 'package:runner085/core/utils/result.dart';

class FirebaseAuthDatasource {
  final FirebaseAuth _auth;

  FirebaseAuthDatasource({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<Result<UserCredential>> signInWithEmail(
    String email,
    String password,
  ) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return Result.success(credential);
    } on FirebaseAuthException catch (e) {
      return Result.failure(
        AppFailure.auth(message: _mapAuthError(e.code)),
      );
    } catch (e) {
      return Result.failure(
        AppFailure.unknown(message: e.toString()),
      );
    }
  }

  Future<Result<UserCredential>> signUpWithEmail(
    String email,
    String password,
  ) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return Result.success(credential);
    } on FirebaseAuthException catch (e) {
      return Result.failure(
        AppFailure.auth(message: _mapAuthError(e.code)),
      );
    } catch (e) {
      return Result.failure(
        AppFailure.unknown(message: e.toString()),
      );
    }
  }

  Future<Result<void>> signOut() async {
    try {
      await _auth.signOut();
      return Result.success(null);
    } catch (e) {
      return Result.failure(
        const AppFailure.auth(message: 'Erro ao sair da conta'),
      );
    }
  }

  Future<Result<void>> resetPassword(String email) async {
    try {
      await _auth.setLanguageCode('pt-BR');
      await _auth.sendPasswordResetEmail(email: email);
      return Result.success(null);
    } on FirebaseAuthException catch (e) {
      return Result.failure(
        AppFailure.auth(message: _mapAuthError(e.code)),
      );
    } catch (e) {
      return Result.failure(
        AppFailure.unknown(message: e.toString()),
      );
    }
  }

  /// Confirma a senha do usuário logado. O Firebase exige um login recente
  /// para excluir a conta.
  Future<Result<void>> reauthenticate(String password) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      return Result.failure(
        const AppFailure.auth(message: 'Entre na conta novamente'),
      );
    }
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: password),
      );
      return Result.success(null);
    } on FirebaseAuthException catch (e) {
      final wrongPassword =
          e.code == 'invalid-credential' || e.code == 'wrong-password';
      return Result.failure(
        AppFailure.auth(
          message: wrongPassword ? 'Senha incorreta' : _mapAuthError(e.code),
        ),
      );
    } catch (e) {
      return Result.failure(
        AppFailure.unknown(message: e.toString()),
      );
    }
  }

  Future<EmailStatus> emailStatus() async {
    final user = _auth.currentUser;
    if (user == null) return EmailStatus.verified; // nada a confirmar
    try {
      await user.reload().timeout(const Duration(seconds: 8));
    } on FirebaseAuthException catch (e) {
      const expired = {
        'user-token-expired',
        'invalid-user-token',
        'user-not-found',
        'user-disabled',
      };
      if (expired.contains(e.code)) return EmailStatus.sessionExpired;
    } catch (_) {
      // Sem conexão: vale o último estado conhecido.
    }
    return (_auth.currentUser ?? user).emailVerified
        ? EmailStatus.verified
        : EmailStatus.unverified;
  }

  Future<Result<void>> sendEmailVerification() =>
      _sendEmail((user) => user.sendEmailVerification());

  Future<Result<void>> requestEmailChange(String newEmail) =>
      _sendEmail((user) => user.verifyBeforeUpdateEmail(newEmail));

  Future<Result<void>> _sendEmail(Future<void> Function(User user) send) async {
    final user = _auth.currentUser;
    if (user == null) {
      return Result.failure(
        const AppFailure.auth(message: 'Entre na conta novamente'),
      );
    }
    try {
      await _auth.setLanguageCode('pt-BR'); // idioma da mensagem
      await send(user);
      return Result.success(null);
    } on FirebaseAuthException catch (e) {
      return Result.failure(
        AppFailure.auth(message: _mapAuthError(e.code)),
      );
    } catch (e) {
      return Result.failure(
        AppFailure.unknown(message: e.toString()),
      );
    }
  }

  Future<Result<void>> deleteCurrentUser() async {
    try {
      await _auth.currentUser?.delete();
      return Result.success(null);
    } on FirebaseAuthException catch (e) {
      return Result.failure(
        AppFailure.auth(message: _mapAuthError(e.code)),
      );
    } catch (e) {
      return Result.failure(
        AppFailure.unknown(message: e.toString()),
      );
    }
  }

  String _mapAuthError(String code) => switch (code) {
        // Projetos novos usam proteção contra enumeração de e-mail e
        // retornam 'invalid-credential' tanto para e-mail quanto para senha.
        'invalid-credential' ||
        'user-not-found' ||
        'wrong-password' =>
          'E-mail ou senha incorretos',
        'network-request-failed' => 'Sem conexão com a internet',
        'missing-email' => 'Informe o e-mail',
        'email-already-in-use' => 'E-mail já está em uso',
        'weak-password' => 'Senha muito fraca',
        'invalid-email' => 'E-mail inválido',
        'user-disabled' => 'Conta desativada',
        'too-many-requests' => 'Muitas tentativas. Tente novamente mais tarde',
        'operation-not-allowed' => 'Operação não permitida',
        _ => 'Erro de autenticação: $code',
      };
}

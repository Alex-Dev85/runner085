import 'package:runner085/core/domain/entities/email_status.dart';
import 'package:runner085/core/domain/entities/user_entity.dart';
import 'package:runner085/core/utils/result.dart';

abstract class AuthRepository {
  Stream<UserEntity?> get authStateChanges;
  Future<UserEntity?> get currentUser;
  Future<Result<UserEntity>> signInWithEmail(String email, String password);
  Future<Result<UserEntity>> signUpWithEmail(
    String email,
    String password,
    String displayName,
  );
  Future<Result<void>> signOut();
  Future<Result<void>> resetPassword(String email);

  /// Consulta o servidor; sem conexão, usa o último estado conhecido.
  Future<EmailStatus> emailStatus();

  Future<Result<void>> sendEmailVerification();

  /// Envia um link para [newEmail]. O e-mail da conta só muda quando o link é
  /// aberto, e então a sessão atual expira.
  Future<Result<void>> requestEmailChange(String newEmail, String password);

  /// Exclui a conta logada e todos os dados dela no servidor. Exige a senha
  /// atual. Se falhar no meio, pode ser chamado de novo.
  Future<Result<void>> deleteAccount(String password);
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:runner085/core/data/user_data/device_account_data.dart';
import 'package:runner085/core/domain/entities/email_status.dart';
import 'package:runner085/core/domain/entities/user_entity.dart';
import 'package:runner085/core/providers/core_providers.dart';
import 'package:runner085/core/utils/result.dart';

/// Watches the Firebase auth state as a stream
final authStateProvider = StreamProvider<UserEntity?>((ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  return authRepo.authStateChanges;
});

/// Notifier for auth actions (sign in, sign up, sign out)
final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<UserEntity?>>((ref) {
  return AuthNotifier(ref);
});

class AuthNotifier extends StateNotifier<AsyncValue<UserEntity?>> {
  final Ref _ref;

  AuthNotifier(this._ref) : super(const AsyncValue.data(null));

  /// True depois que o usuário sai ou exclui a conta pelo app. Se a sessão
  /// terminar com isto em false, foi o Firebase que a encerrou.
  bool get endedByUser => _endedByUser;
  bool _endedByUser = false;

  Future<Result<UserEntity>> signIn(String email, String password) async {
    _endedByUser = false;
    state = const AsyncValue.loading();
    final result =
        await _ref.read(authRepositoryProvider).signInWithEmail(email, password);
    result.when(
      success: (user) => state = AsyncValue.data(user),
      failure: (failure) =>
          state = AsyncValue.error(failure, StackTrace.current),
    );
    return result;
  }

  Future<Result<UserEntity>> signUp(
    String email,
    String password,
    String displayName,
  ) async {
    _endedByUser = false;
    state = const AsyncValue.loading();
    final result = await _ref
        .read(authRepositoryProvider)
        .signUpWithEmail(email, password, displayName);
    // O Firebase avisa o login assim que a conta nasce, antes de o nome ser
    // gravado. Recarrega para o app não ficar com o perfil incompleto.
    if (result.isSuccess) _ref.invalidate(authStateProvider);
    result.when(
      success: (user) => state = AsyncValue.data(user),
      failure: (failure) =>
          state = AsyncValue.error(failure, StackTrace.current),
    );
    return result;
  }

  Future<Result<void>> signOut() async {
    _endedByUser = true;
    final result = await _ref.read(authRepositoryProvider).signOut();
    if (result.isFailure) _endedByUser = false;
    result.when(
      success: (_) => state = const AsyncValue.data(null),
      failure: (failure) =>
          state = AsyncValue.error(failure, StackTrace.current),
    );
    return result;
  }

  Future<Result<void>> sendEmailVerification() =>
      _ref.read(authRepositoryProvider).sendEmailVerification();

  Future<Result<void>> requestEmailChange(String newEmail, String password) =>
      _ref.read(authRepositoryProvider).requestEmailChange(newEmail, password);

  /// Exclui a conta e, em seguida, o que restou dela no aparelho. O lembrete
  /// é cancelado pela própria saída da conta. O erro volta só no resultado:
  /// o usuário continua logado e pode tentar de novo.
  Future<Result<void>> deleteAccount(String password) async {
    final repository = _ref.read(authRepositoryProvider);
    final uid = (await repository.currentUser)?.id;
    _endedByUser = true;
    final result = await repository.deleteAccount(password);
    if (result.isFailure) _endedByUser = false;
    if (result.isSuccess) {
      state = const AsyncValue.data(null);
      if (uid != null) await clearDeviceAccountData(uid);
    }
    return result;
  }

  Future<Result<void>> resetPassword(String email) async {
    return _ref.read(authRepositoryProvider).resetPassword(email);
  }
}

/// Situação do e-mail da conta logada. Consultado ao entrar e sempre que o
/// app volta ao primeiro plano (ver `app.dart`).
final emailStatusProvider = FutureProvider<EmailStatus>((ref) async {
  final uid =
      ref.watch(authStateProvider.select((auth) => auth.valueOrNull?.id));
  if (uid == null) return EmailStatus.verified;
  return ref.watch(authRepositoryProvider).emailStatus();
});

/// Provider for the current user (convenience)
final currentUserProvider = Provider<UserEntity?>((ref) {
  return ref.watch(authStateProvider).valueOrNull;
});

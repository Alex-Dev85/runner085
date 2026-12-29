import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:runner085/core/data/repositories/fake_auth_repository.dart';
import 'package:runner085/core/domain/entities/user_entity.dart';
import 'package:runner085/core/providers/core_providers.dart';
import 'package:runner085/core/utils/result.dart';
import 'package:runner085/features/auth/presentation/providers/auth_provider.dart';

/// Como o Firebase: o login é avisado antes de o nome ser gravado, e a
/// gravação do nome não gera outro aviso.
class _FirebaseLikeRepository extends FakeAuthRepository {
  final _events = StreamController<UserEntity?>.broadcast();
  UserEntity? _user;

  @override
  Stream<UserEntity?> get authStateChanges async* {
    yield _user;
    yield* _events.stream;
  }

  @override
  Future<Result<UserEntity>> signUpWithEmail(
    String email,
    String password,
    String displayName,
  ) async {
    _user = UserEntity(id: 'nova', email: email);
    _events.add(_user);
    await Future<void>.delayed(Duration.zero);
    _user = _user!.copyWith(displayName: displayName);
    return Result.success(_user!);
  }
}

void main() {
  test('o nome do cadastro aparece sem reabrir o app', () async {
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(_FirebaseLikeRepository()),
      ],
    );
    addTearDown(container.dispose);
    final ids = <String?>[];
    container
      ..listen(currentUserProvider, (_, __) {})
      ..listen(
        authStateProvider.select((auth) => auth.valueOrNull?.id),
        (_, id) => ids.add(id),
      );
    await container.read(authStateProvider.future);

    await container
        .read(authNotifierProvider.notifier)
        .signUp('ana@runner085.test', 'segredo', 'Ana Souza');
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(container.read(currentUserProvider)?.displayName, 'Ana Souza');
    // A recarga não pode parecer uma troca de conta.
    expect(ids, ['nova']);
  });
}

enum EmailStatus {
  verified,
  unverified,

  /// O Firebase encerrou a sessão neste aparelho. Acontece ao confirmar a
  /// troca de e-mail: é preciso entrar de novo, já com o endereço novo.
  sessionExpired,
}

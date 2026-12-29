import 'package:runner085/core/data/user_data/user_data_store.dart';

/// Progresso de treinos concluídos do usuário, no documento `progress`:
///
/// ```
/// {
///   completedDates: { workoutId: ISO-8601 },  // ids concluídos = chaves
///   totalMinutes:   int
/// }
/// ```
///
/// A sequência não é guardada: vem de `TrainingStreak`. Versões antigas
/// gravavam `streakDays` e `lastDate`, que saem na próxima gravação.
class WorkoutProgressRepository {
  static const doc = 'progress';

  final UserDataStore _store;

  WorkoutProgressRepository(this._store);

  // ── Leitura ────────────────────────────────────────────────────────────────

  Future<Set<String>> getCompletedIds() async =>
      (await getCompletedDates()).keys.toSet();

  /// Retorna mapa { workoutId → data de conclusão }.
  Future<Map<String, DateTime>> getCompletedDates() async {
    final data = await _store.read(doc);
    return _dates(data);
  }

  Future<int> getTotalMinutes() async =>
      ((await _store.read(doc))?['totalMinutes'] as num?)?.toInt() ?? 0;

  // ── Escrita ────────────────────────────────────────────────────────────────

  /// Marca um workout como concluído e soma os minutos.
  Future<void> markCompleted({
    required String workoutId,
    required int durationMinutes,
    required DateTime date,
  }) async {
    final data = await _store.read(doc);
    final dates = _dates(data);
    if (dates.containsKey(workoutId)) return; // idempotente
    dates[workoutId] = date;

    final total = ((data?['totalMinutes'] as num?)?.toInt() ?? 0) +
        durationMinutes;

    await _store.write(doc, {
      'completedDates': _encode(dates),
      'totalMinutes': total,
    });
  }

  /// Remove a marcação de concluído de um workout (desfazer).
  Future<void> markUncompleted({
    required String workoutId,
    required int durationMinutes,
  }) async {
    final data = await _store.read(doc);
    final dates = _dates(data);
    if (!dates.containsKey(workoutId)) return;
    dates.remove(workoutId);

    final total = ((data?['totalMinutes'] as num?)?.toInt() ?? 0) -
        durationMinutes;

    await _store.write(doc, {
      'completedDates': _encode(dates),
      'totalMinutes': total.clamp(0, 999999),
    });
  }

  /// Limpa todo o progresso (ao trocar de plano).
  Future<void> clearAll() => _store.delete(doc);

  static Map<String, DateTime> _dates(Map<String, dynamic>? data) {
    final raw = data?['completedDates'] as Map?;
    if (raw == null) return {};
    return raw.map(
      (k, v) => MapEntry(k as String, DateTime.parse(v as String)),
    );
  }

  static Map<String, String> _encode(Map<String, DateTime> dates) =>
      dates.map((k, v) => MapEntry(k, v.toIso8601String()));
}

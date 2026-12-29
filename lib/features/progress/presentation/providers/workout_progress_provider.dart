import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:runner085/core/providers/user_data_providers.dart';
import 'package:runner085/features/progress/data/workout_progress_repository.dart';

// ── Repositório ───────────────────────────────────────────────────────────────

/// Recriado quando a conta muda (depende do armazenamento do usuário).
final workoutProgressRepositoryProvider =
    Provider<WorkoutProgressRepository>((ref) {
  return WorkoutProgressRepository(ref.watch(userDataStoreProvider));
});

// ── Estado ────────────────────────────────────────────────────────────────────

class WorkoutProgressState {
  final Set<String> completedIds;
  final Map<String, DateTime> completedDates;
  final int totalMinutes;

  const WorkoutProgressState({
    required this.completedIds,
    required this.completedDates,
    required this.totalMinutes,
  });

  const WorkoutProgressState.empty()
      : completedIds = const {},
        completedDates = const {},
        totalMinutes = 0;

  bool isCompleted(String workoutId) => completedIds.contains(workoutId);

  /// Percentual de conclusão em relação ao total de sessões do plano.
  double completionPercent(int totalSessions) =>
      totalSessions > 0 ? (completedIds.length / totalSessions) * 100 : 0;

  WorkoutProgressState copyWith({
    Set<String>? completedIds,
    Map<String, DateTime>? completedDates,
    int? totalMinutes,
  }) {
    return WorkoutProgressState(
      completedIds: completedIds ?? this.completedIds,
      completedDates: completedDates ?? this.completedDates,
      totalMinutes: totalMinutes ?? this.totalMinutes,
    );
  }
}

// ── Notifier ──────────────────────────────────────────────────────────────────

class WorkoutProgressNotifier
    extends AsyncNotifier<WorkoutProgressState> {
  @override
  Future<WorkoutProgressState> build() async {
    // watch: recarrega o progresso ao trocar de conta.
    ref.watch(workoutProgressRepositoryProvider);
    return _load();
  }

  Future<WorkoutProgressState> _load() async {
    final repo = ref.read(workoutProgressRepositoryProvider);
    final results = await Future.wait([
      repo.getCompletedIds(),
      repo.getCompletedDates(),
      repo.getTotalMinutes(),
    ]);

    return WorkoutProgressState(
      completedIds: results[0] as Set<String>,
      completedDates: results[1] as Map<String, DateTime>,
      totalMinutes: results[2] as int,
    );
  }

  Future<void> markCompleted({
    required String workoutId,
    required int durationMinutes,
  }) async {
    final repo = ref.read(workoutProgressRepositoryProvider);
    await repo.markCompleted(
      workoutId: workoutId,
      durationMinutes: durationMinutes,
      date: DateTime.now(),
    );
    state = AsyncValue.data(await _load());
  }

  Future<void> markUncompleted({
    required String workoutId,
    required int durationMinutes,
  }) async {
    final repo = ref.read(workoutProgressRepositoryProvider);
    await repo.markUncompleted(
      workoutId: workoutId,
      durationMinutes: durationMinutes,
    );
    state = AsyncValue.data(await _load());
  }

  /// Limpa o progresso ao ativar um novo plano.
  Future<void> reset() async {
    await ref.read(workoutProgressRepositoryProvider).clearAll();
    state = const AsyncValue.data(WorkoutProgressState.empty());
  }
}

final workoutProgressProvider =
    AsyncNotifierProvider<WorkoutProgressNotifier, WorkoutProgressState>(
  WorkoutProgressNotifier.new,
);

// ── Helpers derivados ─────────────────────────────────────────────────────────

/// Conjunto de datas em que treinos foram concluídos.
final completedTrainingDaysProvider = Provider<Set<DateTime>>((ref) {
  final progress = ref.watch(workoutProgressProvider).valueOrNull;
  if (progress == null) return {};
  return progress.completedDates.values
      .map((d) => DateTime(d.year, d.month, d.day))
      .toSet();
});

/// Se um workout específico está concluído.
final isWorkoutCompletedProvider =
    Provider.family<bool, String>((ref, workoutId) {
  final progress = ref.watch(workoutProgressProvider).valueOrNull;
  return progress?.isCompleted(workoutId) ?? false;
});

import 'package:runner085/features/plans/domain/entities/active_plan.dart';

/// Treinos seguidos do plano feitos sem faltar. Dia de descanso não conta nem
/// quebra; só um treino de um dia que já passou, e não foi feito, quebra.
///
/// É sempre calculada a partir dos treinos marcados, nunca guardada: assim
/// desmarcar um treino (ou marcá-lo com atraso) corrige a sequência sozinho.
class TrainingStreak {
  /// Sequência em andamento.
  final int current;

  /// Tamanho da última sequência, quando ela foi perdida; senão, 0.
  final int lost;

  const TrainingStreak({this.current = 0, this.lost = 0});

  bool get isBroken => lost > 0;

  factory TrainingStreak.of(
    ActivePlan? plan,
    Set<String> completedIds,
    DateTime now,
  ) {
    if (plan == null) return const TrainingStreak();
    final today = DateTime(now.year, now.month, now.day);

    var run = 0;
    var missed = false;
    for (final (:date, :workout) in plan.schedule.reversed) {
      if (completedIds.contains(workout.id)) {
        run++;
      } else if (date.isBefore(today)) {
        if (run > 0) break;
        missed = true;
      }
      // Treino de hoje ou futuro ainda não feito: não conta nem quebra.
    }
    return missed ? TrainingStreak(lost: run) : TrainingStreak(current: run);
  }
}

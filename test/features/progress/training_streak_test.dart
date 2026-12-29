import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:runner085/core/data/user_data/user_data_store.dart';
import 'package:runner085/core/providers/user_data_providers.dart';
import 'package:runner085/features/plans/data/datasources/local_plan_datasource.dart';
import 'package:runner085/features/plans/domain/entities/active_plan.dart';
import 'package:runner085/features/plans/presentation/providers/active_plan_provider.dart';
import 'package:runner085/features/progress/domain/training_streak.dart';
import 'package:runner085/features/progress/presentation/providers/training_streak_provider.dart';
import 'package:runner085/features/progress/presentation/providers/workout_progress_provider.dart';

void main() {
  late ActivePlan plan;

  setUp(() async {
    final plans = await const LocalPlanDatasource().fetchAll();
    plan = ActivePlan(
      plan: plans.firstWhere((p) => p.name == '5 km Intermediário'),
      startDate: DateTime(2026, 12, 29), // terça
    );
  });

  /// Conclui os treinos nas posições [done] e avalia no dia do treino [today],
  /// deslocado por [offset] dias.
  TrainingStreak streak(Set<int> done, int today, {int offset = 0}) {
    final schedule = plan.schedule;
    final date = schedule[today].date;
    return TrainingStreak.of(
      plan,
      {for (final i in done) schedule[i].workout.id},
      DateTime(date.year, date.month, date.day + offset, 20),
    );
  }

  test('nada feito: sem sequência e nada perdido', () {
    expect(streak({}, 0).current, 0);
    expect(streak({}, 0).isBroken, isFalse);
    expect(streak({}, 3).isBroken, isFalse);
  });

  test('descanso entre os treinos não quebra', () {
    // Terça, quinta, sexta e domingo: há descanso no meio.
    expect(streak({0, 1, 2, 3}, 3).current, 4);
    expect(streak({0}, 0, offset: 1).current, 1);
  });

  test('treino de hoje pendente não quebra', () {
    expect(streak({0, 1}, 2).current, 2);
    expect(streak({0, 1, 2}, 2).current, 3);
  });

  test('faltar a um treino quebra e informa o que foi perdido', () {
    final result = streak({0, 1}, 2, offset: 1);
    expect(result.current, 0);
    expect(result.lost, 2);
  });

  test('depois da falta, o próximo treino recomeça em 1', () {
    final result = streak({0, 1, 3}, 3);
    expect(result.current, 1);
    expect(result.isBroken, isFalse);
  });

  test('fazer o treino com atraso recupera a sequência', () {
    expect(streak({0, 1, 2, 3}, 3, offset: 1).current, 4);
  });

  test('treino adiantado conta', () {
    expect(streak({0, 1}, 0).current, 2);
  });

  test('sem plano ativo não há sequência', () {
    final result = TrainingStreak.of(null, {'w1'}, DateTime(2027));
    expect(result.current, 0);
    expect(result.isBroken, isFalse);
  });

  test('desmarcar o treino desfaz a sequência', () async {
    final container = ProviderContainer(
      overrides: [
        userDataStoreProvider.overrideWithValue(InMemoryUserDataStore()),
      ],
    );
    addTearDown(container.dispose);
    await container
        .read(activePlanRepositoryProvider)
        .setActivePlan(plan.plan.id, DateTime.now());
    final active = (await container.read(activePlanProvider.future))!;
    await container.read(workoutProgressProvider.future);
    final notifier = container.read(workoutProgressProvider.notifier);
    final id = active.schedule.first.workout.id;

    await notifier.markCompleted(workoutId: id, durationMinutes: 35);
    expect(container.read(trainingStreakProvider).current, 1);

    await notifier.markUncompleted(workoutId: id, durationMinutes: 35);
    expect(container.read(trainingStreakProvider).current, 0);
    expect(container.read(trainingStreakProvider).isBroken, isFalse);
  });

  test('todos os planos: um treino por dia, sem id repetido', () async {
    for (final p in await const LocalPlanDatasource().fetchAll()) {
      final schedule =
          ActivePlan(plan: p, startDate: DateTime(2026, 12, 30)).schedule;
      final ids = schedule.map((s) => s.workout.id).toSet();
      final days = schedule.map((s) => s.date).toSet();
      expect(schedule, hasLength(p.totalSessions), reason: p.name);
      expect(ids, hasLength(schedule.length), reason: p.name);
      expect(days, hasLength(schedule.length), reason: p.name);
    }
  });
}

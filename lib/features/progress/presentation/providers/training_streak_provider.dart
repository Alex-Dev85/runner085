import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:runner085/features/plans/presentation/providers/active_plan_provider.dart';
import 'package:runner085/features/progress/domain/training_streak.dart';
import 'package:runner085/features/progress/presentation/providers/workout_progress_provider.dart';

/// Depende do dia de hoje: `app.dart` recalcula quando o app volta à tela.
final trainingStreakProvider = Provider<TrainingStreak>((ref) {
  final plan = ref.watch(activePlanProvider).valueOrNull;
  final progress = ref.watch(workoutProgressProvider).valueOrNull;
  return TrainingStreak.of(
    plan,
    progress?.completedIds ?? const {},
    DateTime.now(),
  );
});

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:runner085/app/bootstrap.dart';
import 'package:runner085/core/providers/user_data_providers.dart';
import 'package:runner085/features/help/data/device_details_service.dart';
import 'package:runner085/features/help/data/feedback_repository.dart';
import 'package:runner085/features/help/domain/feedback_report.dart';

/// Null quando ninguém está logado (as regras exigem o uid).
final feedbackRepositoryProvider = Provider<FeedbackRepository?>((ref) {
  if (AppBootstrap.demoMode) return DemoFeedbackRepository();
  final uid = ref.watch(currentUserIdProvider);
  return uid == null ? null : FirestoreFeedbackRepository(uid: uid);
});

final deviceDetailsProvider =
    FutureProvider<DeviceDetails>((ref) => loadDeviceDetails());

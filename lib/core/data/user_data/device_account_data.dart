import 'package:shared_preferences/shared_preferences.dart';

import 'package:runner085/core/data/user_data/legacy_device_data.dart';
import 'package:runner085/core/data/user_data/user_data_store.dart';
import 'package:runner085/core/utils/constants.dart';

/// Remove do aparelho o que é da conta [uid], depois de excluída. O tema
/// continua: é uma preferência das telas antes do login.
Future<void> clearDeviceAccountData(String uid) async {
  // Inclui os dados antigos sem dono, que senão migrariam para a próxima
  // conta a entrar.
  final store = MigratingUserDataStore(LocalUserDataStore(uid: uid));
  for (final doc in userDataDocs) {
    await store.delete(doc);
  }
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('${AppConstants.keyOnboardingCompleted}_$uid');
}

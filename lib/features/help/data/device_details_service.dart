import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:runner085/core/utils/constants.dart';
import 'package:runner085/features/help/domain/feedback_report.dart';

/// Lê versão do app, modelo e sistema. Nunca falha: um dado indisponível não
/// pode impedir o usuário de reportar um problema.
Future<DeviceDetails> loadDeviceDetails() async {
  var appVersion = AppConstants.appVersion;
  try {
    final info = await PackageInfo.fromPlatform();
    appVersion = '${info.version}+${info.buildNumber}';
  } catch (e) {
    debugPrint('Versão do app indisponível: $e');
  }

  var device = 'desconhecido';
  var system = kIsWeb ? 'web' : defaultTargetPlatform.name;
  try {
    final plugin = DeviceInfoPlugin();
    if (kIsWeb) {
      device = (await plugin.webBrowserInfo).browserName.name;
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      final info = await plugin.androidInfo;
      device = '${info.manufacturer} ${info.model}';
      system = 'Android ${info.version.release} (SDK ${info.version.sdkInt})';
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      final info = await plugin.iosInfo;
      device = info.utsname.machine;
      system = '${info.systemName} ${info.systemVersion}';
    }
  } catch (e) {
    debugPrint('Dados do aparelho indisponíveis: $e');
  }

  return DeviceDetails(appVersion: appVersion, device: device, system: system);
}

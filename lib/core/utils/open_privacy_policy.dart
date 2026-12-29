import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:runner085/core/utils/constants.dart';
import 'package:runner085/core/utils/extensions.dart';

/// Abre a política de privacidade no navegador.
Future<void> openPrivacyPolicy(BuildContext context) async {
  var opened = false;
  try {
    opened = await launchUrl(
      Uri.parse(AppConstants.privacyPolicyUrl),
      mode: LaunchMode.externalApplication,
    );
  } catch (e) {
    debugPrint('Falha ao abrir a política de privacidade: $e');
  }
  if (!opened && context.mounted) {
    context.showSnackBar(
      'Não foi possível abrir. Acesse ${AppConstants.privacyPolicyUrl}',
      isError: true,
    );
  }
}

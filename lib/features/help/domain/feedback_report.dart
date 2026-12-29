/// Tipo de mensagem enviada pela tela de Ajuda. O [name] é o valor gravado
/// no Firestore e validado em `firestore.rules`.
enum FeedbackType { problem, suggestion }

/// Dados do app e do aparelho enviados junto com um reporte de problema.
class DeviceDetails {
  final String appVersion;
  final String device;
  final String system;

  const DeviceDetails({
    required this.appVersion,
    required this.device,
    required this.system,
  });

  Map<String, String> toJson() => {
        'appVersion': appVersion,
        'device': device,
        'system': system,
      };
}

class FeedbackReport {
  static const minLength = 10;
  static const maxLength = 2000;

  final FeedbackType type;
  final String message;

  /// Só vai nos reportes de problema.
  final DeviceDetails? details;

  const FeedbackReport({
    required this.type,
    required this.message,
    this.details,
  });

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'message': message,
        ...?details?.toJson(),
      };

  /// Mensagem de erro para o campo de texto, ou null se estiver válido.
  static String? validateMessage(String? value) {
    final length = value?.trim().length ?? 0;
    if (length < minLength) {
      return 'Escreva pelo menos $minLength caracteres';
    }
    if (length > maxLength) return 'Use no máximo $maxLength caracteres';
    return null;
  }
}

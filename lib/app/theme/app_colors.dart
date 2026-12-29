import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary palette
  static const Color primary = Color(0xFF1E88E5);
  static const Color primaryDark = Color(0xFF1565C0);
  static const Color primaryLight = Color(0xFF42A5F5);

  /// Fundo dos cartões de destaque, sempre com texto branco. Não usa as
  /// cores do tema: elas clareiam (no escuro o início, no claro o fim) e o
  /// texto some.
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDark, Color(0xFF0D47A1)],
  );

  // Secondary palette
  static const Color secondary = Color(0xFFFF6D00);
  static const Color secondaryDark = Color(0xFFE65100);
  static const Color secondaryLight = Color(0xFFFF9E40);

  // Training zones
  static const Color zone1Recovery = Color(0xFF4CAF50);
  static const Color zone2Easy = Color(0xFF8BC34A);
  static const Color zone3Moderate = Color(0xFFFFEB3B);
  static const Color zone4Threshold = Color(0xFFFF9800);
  static const Color zone5Max = Color(0xFFF44336);

  /// Texto sobre a cor de uma zona: escuro, porque a Z3 é amarela.
  static const Color onZone = Color(0xFF1A1A1A);

  /// Versão de [color] para textos e ícones sobre o fundo das telas.
  ///
  /// As cores vivas das zonas e de status somem no tema claro (a Z3 é
  /// amarela), então ali cada uma tem um tom escuro. No tema escuro não mudam.
  static Color readable(Color color, Brightness brightness) {
    if (brightness == Brightness.dark) return color;
    return switch (color) {
      zone1Recovery => const Color(0xFF1B5E20), // também é o success
      zone2Easy => const Color(0xFF3F6212),
      zone3Moderate => const Color(0xFF6B5500),
      zone4Threshold => const Color(0xFF8F4300),
      zone5Max => const Color(0xFFB71C1C),
      secondary => const Color(0xFFA33B00),
      _ => color,
    };
  }

  // Semantic colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFC107);
  static const Color error = Color(0xFFE53935);
  static const Color info = Color(0xFF2196F3);

  // Neutral
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
}

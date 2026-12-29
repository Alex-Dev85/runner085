import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:runner085/app/theme/app_colors.dart';
import 'package:runner085/features/plans/domain/enums/training_zone.dart';

/// Contraste WCAG; 4,5 é o mínimo para texto comum.
double contrast(Color a, Color b) {
  final la = a.computeLuminance() + 0.05;
  final lb = b.computeLuminance() + 0.05;
  return la > lb ? la / lb : lb / la;
}

void main() {
  test('texto branco é legível em todo o degradê de destaque', () {
    // 0.85 é a menor opacidade usada nos textos sobre o degradê.
    final faded = Colors.white.withValues(alpha: 0.85);
    for (final color in AppColors.brandGradient.colors) {
      expect(contrast(Colors.white, color), greaterThanOrEqualTo(4.5));
      expect(
        contrast(Color.alphaBlend(faded, color), color),
        greaterThanOrEqualTo(4.5),
      );
    }
  });

  test('o título do treino é legível sobre a cor de cada zona', () {
    for (final zone in TrainingZone.values) {
      expect(
        contrast(AppColors.onZone, zone.color),
        greaterThanOrEqualTo(4.5),
        reason: zone.name,
      );
    }
  });

  test('zonas e status são legíveis como texto nos dois temas', () {
    final colors = [
      for (final zone in TrainingZone.values) zone.color,
      AppColors.success,
      AppColors.secondary,
    ];
    for (final brightness in Brightness.values) {
      final surface = ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: brightness,
      ).surfaceContainerLow;
      for (final color in colors) {
        final text = AppColors.readable(color, brightness);
        expect(
          contrast(text, surface),
          greaterThanOrEqualTo(4.5),
          reason: '$color em $brightness',
        );
        // Selos: fundo com a própria cor a até 18%. Os das zonas só têm
        // ícone, que exige 3; o de concluído tem texto.
        final badge = Color.alphaBlend(color.withValues(alpha: 0.18), surface);
        expect(
          contrast(text, badge),
          greaterThanOrEqualTo(color == AppColors.success ? 4.5 : 3),
          reason: 'selo $color em $brightness',
        );
      }
    }
  });
}

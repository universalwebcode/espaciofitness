import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Utilidades de contraste WCAG 2.x.
abstract final class Contrast {
  static const double aaNormalText = 4.5;

  static double ratio(Color foreground, Color background) {
    final lighter = math.max(foreground.computeLuminance(), background.computeLuminance());
    final darker = math.min(foreground.computeLuminance(), background.computeLuminance());
    return (lighter + 0.05) / (darker + 0.05);
  }

  static bool meetsAaNormalText(Color foreground, Color background) {
    return ratio(foreground, background) >= aaNormalText;
  }
}

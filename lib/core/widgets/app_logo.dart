import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';

/// Wordmark de texto. Mas adelante se podra reemplazar por un asset SVG.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.fontSize = 28,
    this.textAlign = TextAlign.start,
  });

  final double fontSize;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final TextStyle? style = Theme.of(context).textTheme.headlineLarge?.copyWith(
      fontSize: fontSize,
      color: Theme.of(context).colorScheme.primary,
    );

    return Semantics(
      header: true,
      label: AppConfig.appName,
      child: Text(
        AppConfig.appName,
        textAlign: textAlign,
        style: style,
      ),
    );
  }
}

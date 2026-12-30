import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/password_rules.dart';

class PasswordStrengthMeter extends StatelessWidget {
  const PasswordStrengthMeter({super.key, required this.strength});

  final PasswordStrength strength;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final (String label, double value, Color color) = switch (strength) {
      PasswordStrength.empty => (l10n.passwordStrengthEmpty, 0, colors.outline),
      PasswordStrength.weak => (l10n.passwordStrengthWeak, 0.33, colors.error),
      PasswordStrength.medium => (
        l10n.passwordStrengthMedium,
        0.66,
        colors.tertiary,
      ),
      PasswordStrength.strong => (
        l10n.passwordStrengthStrong,
        1,
        colors.primary,
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(value: value, color: color),
        const Gap(AppSpacing.xxs),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

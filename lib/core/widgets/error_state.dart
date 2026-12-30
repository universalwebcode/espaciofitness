import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_spacing.dart';
import 'primary_button.dart';

class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.message,
    required this.onRetry,
    this.title,
  });

  final String message;
  final VoidCallback onRetry;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            PhosphorIconsRegular.warningCircle,
            size: 40,
            color: colors.error,
          ),
          const Gap(AppSpacing.sm),
          Text(
            title ?? l10n.errorTitle,
            textAlign: TextAlign.center,
            style: textTheme.titleLarge,
          ),
          const Gap(AppSpacing.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium,
          ),
          const Gap(AppSpacing.md),
          PrimaryButton(
            label: l10n.retryAction,
            onPressed: onRetry,
            icon: PhosphorIconsRegular.arrowClockwise,
            expanded: false,
          ),
        ],
      ),
    );
  }
}

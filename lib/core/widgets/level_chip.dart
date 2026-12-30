import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_semantic_colors.dart';
import '../theme/app_spacing.dart';

enum RoutineLevel { beginner, intermediate, advanced }

class LevelChip extends StatelessWidget {
  const LevelChip({super.key, required this.level});

  final RoutineLevel level;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppSemanticColors semantic = context.semanticColors;
    final (String label, Color background, Color foreground) = switch (level) {
      RoutineLevel.beginner => (
        l10n.levelBeginner,
        semantic.beginnerContainer,
        semantic.onBeginner,
      ),
      RoutineLevel.intermediate => (
        l10n.levelIntermediate,
        semantic.intermediateContainer,
        semantic.onIntermediate,
      ),
      RoutineLevel.advanced => (
        l10n.levelAdvanced,
        semantic.advancedContainer,
        semantic.onAdvanced,
      ),
    };

    return Semantics(
      label: label,
      child: Container(
        constraints: const BoxConstraints(minHeight: 32),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadii.chip),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: foreground,
          ),
        ),
      ),
    );
  }
}

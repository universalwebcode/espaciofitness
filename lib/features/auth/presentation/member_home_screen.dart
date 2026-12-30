import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/app_localizations.dart';
import '../../routines/presentation/member_nav.dart';
import 'auth_controller.dart';

class MemberHomeScreen extends ConsumerWidget {
  const MemberHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String gymName =
        ref.watch(authControllerProvider).activeMembership?.gymName ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(gymName),
        actions: [
          IconButton(
            tooltip: l10n.navProfile,
            onPressed: () => context.go('/perfil'),
            icon: const Icon(PhosphorIconsRegular.user),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            const Gap(AppSpacing.lg),
            EmptyState(
              icon: PhosphorIconsRegular.barbell,
              title: l10n.memberHomeTitle,
              message: l10n.memberHomeBody,
            ),
          ],
        ),
      ),
      bottomNavigationBar: const MemberNavBar(currentIndex: 0),
    );
  }
}

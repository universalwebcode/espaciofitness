import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/app_localizations.dart';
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
      bottomNavigationBar: AppBottomNav(
        currentIndex: 0,
        onDestinationSelected: (int index) {
          if (index == 3) {
            context.go('/perfil');
          }
        },
        items: [
          AppBottomNavItem(
            icon: PhosphorIconsRegular.house,
            selectedIcon: PhosphorIconsFill.house,
            label: l10n.navHome,
          ),
          AppBottomNavItem(
            icon: PhosphorIconsRegular.barbell,
            selectedIcon: PhosphorIconsFill.barbell,
            label: l10n.navRoutines,
          ),
          AppBottomNavItem(
            icon: PhosphorIconsRegular.users,
            selectedIcon: PhosphorIconsFill.users,
            label: l10n.navMeetups,
          ),
          AppBottomNavItem(
            icon: PhosphorIconsRegular.user,
            selectedIcon: PhosphorIconsFill.user,
            label: l10n.navProfile,
          ),
        ],
      ),
    );
  }
}

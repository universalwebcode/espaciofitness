import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../core/widgets/app_bottom_nav.dart';
import '../../../l10n/app_localizations.dart';

class MemberNavBar extends StatelessWidget {
  const MemberNavBar({super.key, required this.currentIndex});

  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppBottomNav(
      currentIndex: currentIndex,
      onDestinationSelected: (int index) {
        switch (index) {
          case 0:
            context.go('/socio');
          case 1:
            context.go('/socio/rutinas');
          case 3:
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
    );
  }
}

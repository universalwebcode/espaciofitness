import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/auth_session_state.dart';
import '../domain/gym_membership.dart';
import 'auth_controller.dart';

class GymSelectorScreen extends ConsumerWidget {
  const GymSelectorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthSessionState auth = ref.watch(authControllerProvider);
    final List<GymMembership> gyms = auth.activeMemberships;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AppLogo(textAlign: TextAlign.center),
                  const Gap(AppSpacing.md),
                  Text(
                    l10n.gymSelectorTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const Gap(AppSpacing.md),
                  if (gyms.isEmpty)
                    EmptyState(
                      icon: PhosphorIconsRegular.buildings,
                      title: l10n.noGymTitle,
                      message: l10n.noGymMessage,
                    )
                  else
                    Expanded(
                      child: ListView.separated(
                        itemCount: gyms.length,
                        separatorBuilder: (_, _) => const Gap(AppSpacing.sm),
                        itemBuilder: (BuildContext context, int index) {
                          final GymMembership gym = gyms[index];
                          return AppCard(
                            onTap: () => ref
                                .read(authControllerProvider.notifier)
                                .selectGym(gym.gymId),
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(gym.gymName),
                              subtitle: Text(
                                gym.isAdmin ? l10n.roleAdmin : l10n.roleMember,
                              ),
                              trailing: const Icon(PhosphorIconsRegular.caretRight),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

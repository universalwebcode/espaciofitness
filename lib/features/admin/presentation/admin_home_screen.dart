import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../core/config/supabase_bootstrap.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/auth_controller.dart';

class AdminHomeScreen extends ConsumerStatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  ConsumerState<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends ConsumerState<AdminHomeScreen> {
  late Future<List<Map<String, dynamic>>> _members;

  @override
  void initState() {
    super.initState();
    _members = _load();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final String? gymId = ref.read(authControllerProvider).activeGymId;
    if (gymId == null || !isSupabaseReady) {
      return const <Map<String, dynamic>>[];
    }
    return ref.read(authRepositoryProvider).listGymMembers(gymId);
  }

  @override
  Widget build(BuildContext context) {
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PrimaryButton(
              label: l10n.createMemberAction,
              onPressed: () => context.go('/admin/socios/nuevo'),
            ),
            const Gap(AppSpacing.md),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _members,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const LoadingSkeletonList();
                  }
                  if (snapshot.hasError) {
                    return ErrorState(
                      message: l10n.errorMessage,
                      onRetry: () => setState(() => _members = _load()),
                    );
                  }
                  final List<Map<String, dynamic>> rows =
                      snapshot.data ?? const <Map<String, dynamic>>[];
                  if (rows.isEmpty) {
                    return EmptyState(
                      icon: PhosphorIconsRegular.users,
                      title: l10n.noMembersTitle,
                      message: l10n.noMembersMessage,
                    );
                  }
                  return ListView.separated(
                    itemCount: rows.length,
                    separatorBuilder: (_, _) => const Gap(AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final Map<String, dynamic> row = rows[index];
                      return AppCard(
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(row['display_name'] as String? ?? ''),
                          subtitle: Text(row['email'] as String? ?? ''),
                          trailing: Text(row['role'] as String? ?? ''),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

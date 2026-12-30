import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/password_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_messages.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/auth_controller.dart';

class CreateMemberScreen extends ConsumerStatefulWidget {
  const CreateMemberScreen({super.key});

  @override
  ConsumerState<CreateMemberScreen> createState() => _CreateMemberScreenState();
}

class _CreateMemberScreenState extends ConsumerState<CreateMemberScreen> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _busy = false;
  String? _error;
  CreatedMemberResult? _result;

  @override
  void dispose() {
    _email.dispose();
    _name.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final String? gymId = ref.read(authControllerProvider).activeGymId;
    if (gymId == null) {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final CreatedMemberResult result = await ref
          .read(authRepositoryProvider)
          .createMember(
            gymId: gymId,
            email: _email.text,
            displayName: _name.text,
            initialPassword: _password.text,
          );
      setState(() => _result = result);
    } catch (error) {
      setState(() => _error = friendlyAuthError(error));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.createMemberTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AppTextField(label: l10n.displayNameLabel, controller: _name),
          const Gap(AppSpacing.sm),
          AppTextField(
            label: l10n.emailLabel,
            controller: _email,
            keyboardType: TextInputType.emailAddress,
          ),
          const Gap(AppSpacing.sm),
          PasswordField(
            label: l10n.initialPasswordLabel,
            controller: _password,
            helperText: l10n.initialPasswordHelper,
          ),
          if (_error != null) ...[
            const Gap(AppSpacing.sm),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          if (_result != null) ...[
            const Gap(AppSpacing.md),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_result!.message),
                  if (_result!.initialPassword != null) ...[
                    const Gap(AppSpacing.sm),
                    Text(l10n.initialPasswordOnce),
                    const Gap(AppSpacing.xs),
                    SelectableText(
                      _result!.initialPassword!,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ],
              ),
            ),
          ],
          const Gap(AppSpacing.md),
          PrimaryButton(
            label: l10n.createMemberAction,
            isLoading: _busy,
            onPressed: _submit,
          ),
          const Gap(AppSpacing.sm),
          SecondaryButton(
            label: l10n.backAction,
            onPressed: () => context.go('/admin'),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/password_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/auth_session_state.dart';
import '../domain/password_rules.dart';
import 'auth_controller.dart';
import 'password_strength_meter.dart';

class CreatePasswordScreen extends ConsumerStatefulWidget {
  const CreatePasswordScreen({super.key});

  @override
  ConsumerState<CreatePasswordScreen> createState() =>
      _CreatePasswordScreenState();
}

class _CreatePasswordScreenState extends ConsumerState<CreatePasswordScreen> {
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthSessionState auth = ref.watch(authControllerProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                const AppLogo(textAlign: TextAlign.center),
                const Gap(AppSpacing.md),
                Text(
                  l10n.createPasswordTitle,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const Gap(AppSpacing.xs),
                Text(l10n.createPasswordBody),
                const Gap(AppSpacing.md),
                PasswordField(
                  label: l10n.newPasswordLabel,
                  controller: _password,
                  helperText: l10n.newPasswordHelper,
                  onChanged: (_) => setState(() {}),
                ),
                const Gap(AppSpacing.xs),
                PasswordStrengthMeter(
                  strength: PasswordRules.strength(_password.text),
                ),
                const Gap(AppSpacing.sm),
                PasswordField(
                  label: l10n.confirmPasswordLabel,
                  controller: _confirm,
                ),
                if (auth.errorMessage != null) ...[
                  const Gap(AppSpacing.sm),
                  Text(
                    auth.errorMessage!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ],
                const Gap(AppSpacing.md),
                PrimaryButton(
                  label: l10n.savePasswordAction,
                  isLoading: auth.isBusy,
                  onPressed: () => ref
                      .read(authControllerProvider.notifier)
                      .completeRequiredPasswordChange(
                        newPassword: _password.text,
                        confirmation: _confirm.text,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

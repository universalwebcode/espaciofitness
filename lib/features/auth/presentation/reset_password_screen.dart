import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/password_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/auth_session_state.dart';
import '../domain/password_rules.dart';
import 'auth_controller.dart';
import 'password_strength_meter.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthSessionState auth = ref.watch(authControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.resetPasswordTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              PasswordField(
                label: l10n.newPasswordLabel,
                controller: _password,
                onChanged: (_) => setState(() {}),
              ),
              const Gap(AppSpacing.xs),
              PasswordStrengthMeter(
                strength: PasswordRules.strength(_password.text),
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
                    .finishPasswordRecovery(_password.text),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

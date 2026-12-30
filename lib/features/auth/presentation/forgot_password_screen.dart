import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/auth_session_state.dart';
import 'auth_controller.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final TextEditingController _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthSessionState auth = ref.watch(authControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.forgotPasswordTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                Text(l10n.forgotPasswordBody),
                const Gap(AppSpacing.md),
                AppTextField(
                  label: l10n.emailLabel,
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                ),
                if (auth.errorMessage != null) ...[
                  const Gap(AppSpacing.sm),
                  Text(
                    auth.errorMessage!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ],
                if (auth.infoMessage != null) ...[
                  const Gap(AppSpacing.sm),
                  Text(auth.infoMessage!),
                ],
                const Gap(AppSpacing.md),
                PrimaryButton(
                  label: l10n.sendResetAction,
                  isLoading: auth.isBusy,
                  onPressed: () => ref
                      .read(authControllerProvider.notifier)
                      .sendPasswordReset(_email.text),
                ),
                const Gap(AppSpacing.sm),
                SecondaryButton(
                  label: l10n.backToLoginAction,
                  onPressed: () => context.go('/login'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

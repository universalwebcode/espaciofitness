import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/password_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/auth_session_state.dart';
import 'auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthSessionState auth = ref.watch(authControllerProvider);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                const Gap(AppSpacing.lg),
                const AppLogo(textAlign: TextAlign.center),
                const Gap(AppSpacing.sm),
                Text(
                  l10n.loginTitle,
                  textAlign: TextAlign.center,
                  style: textTheme.headlineSmall,
                ),
                const Gap(AppSpacing.xs),
                Text(
                  l10n.loginSubtitle,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium,
                ),
                const Gap(AppSpacing.lg),
                AppTextField(
                  label: l10n.emailLabel,
                  controller: _email,
                  hint: l10n.emailHint,
                  helperText: l10n.emailHelper,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                ),
                const Gap(AppSpacing.sm),
                PasswordField(
                  label: l10n.passwordLabel,
                  controller: _password,
                  textInputAction: TextInputAction.done,
                ),
                if (auth.errorMessage != null) ...[
                  const Gap(AppSpacing.sm),
                  Text(
                    auth.errorMessage!,
                    style: textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const Gap(AppSpacing.md),
                PrimaryButton(
                  label: l10n.loginAction,
                  isLoading: auth.isBusy,
                  onPressed: () => ref.read(authControllerProvider.notifier).signIn(
                    email: _email.text,
                    password: _password.text,
                  ),
                ),
                const Gap(AppSpacing.sm),
                TextButton(
                  onPressed: () => context.go('/olvide-contrasena'),
                  child: Text(l10n.forgotPasswordAction),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

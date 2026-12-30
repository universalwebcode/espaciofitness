import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../l10n/app_localizations.dart';

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppLogo(),
              const SizedBox(height: 24),
              const SizedBox(
                width: 180,
                child: LoadingSkeleton(height: 12),
              ),
              const SizedBox(height: 12),
              Text(AppLocalizations.of(context).loadingLabel),
            ],
          ),
        ),
      ),
    );
  }
}

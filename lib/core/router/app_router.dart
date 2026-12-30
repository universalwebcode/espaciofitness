import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/admin/presentation/admin_home_screen.dart';
import '../../features/admin/presentation/create_member_screen.dart';
import '../../features/auth/domain/auth_redirect.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/create_password_screen.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/gym_selector_screen.dart';
import '../../features/auth/presentation/loading_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/member_home_screen.dart';
import '../../features/auth/presentation/profile_screen.dart';
import '../../features/auth/presentation/reset_password_screen.dart';
import '../../features/design_gallery/presentation/design_gallery_screen.dart';
import '../../features/routines/presentation/exercise_detail_screen.dart';
import '../../features/routines/presentation/routine_detail_screen.dart';
import '../../features/routines/presentation/routines_list_screen.dart';
import 'auth_refresh.dart';

part 'app_router.g.dart';

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final AuthRefresh refresh = AuthRefresh(ref);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: refresh,
    redirect: (context, state) {
      return resolveAuthRedirect(
        auth: ref.read(authControllerProvider),
        location: state.matchedLocation,
      );
    },
    routes: [
      GoRoute(path: '/', redirect: (_, _) => '/login'),
      GoRoute(
        path: '/cargando',
        builder: (context, state) => const LoadingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/olvide-contrasena',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/restablecer-contrasena',
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: '/crear-contrasena',
        builder: (context, state) => const CreatePasswordScreen(),
      ),
      GoRoute(
        path: '/elegir-gimnasio',
        builder: (context, state) => const GymSelectorScreen(),
      ),
      GoRoute(
        path: '/socio',
        builder: (context, state) => const MemberHomeScreen(),
      ),
      GoRoute(
        path: '/socio/rutinas',
        builder: (context, state) => const RoutinesListScreen(),
      ),
      GoRoute(
        path: '/socio/rutinas/:routineId',
        builder: (context, state) => RoutineDetailScreen(
          routineId: state.pathParameters['routineId']!,
        ),
      ),
      GoRoute(
        path: '/socio/ejercicios/:exerciseId',
        builder: (context, state) => ExerciseDetailScreen(
          exerciseId: state.pathParameters['exerciseId']!,
        ),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminHomeScreen(),
      ),
      GoRoute(
        path: '/admin/socios/nuevo',
        builder: (context, state) => const CreateMemberScreen(),
      ),
      GoRoute(
        path: '/perfil',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/dev/design',
        builder: (context, state) => const DesignGalleryScreen(),
      ),
    ],
  );
}

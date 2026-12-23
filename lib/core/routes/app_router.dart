import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../features/auth/providers/check_email_provider.dart';
import '../../features/auth/providers/email_verification_provider.dart';
import '../../features/auth/providers/forgot_password_provider.dart';
import '../../features/auth/providers/google_auth_provider.dart';
import '../../features/auth/providers/login_provider.dart';
import '../../features/auth/providers/registration_provider.dart';
import '../../features/auth/screens/check_email_screen.dart';
import '../../features/auth/screens/email_verification_screen.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/auth/screens/google_auth_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/registration_screen.dart';
import '../../features/auth/screens/welcome_screen.dart';
import '../../features/splash/screens/splash_screen.dart';
import '../theme/app_dimensions.dart';
import 'app_routes.dart';

/// Creates the application's router.
///
/// It is a factory rather than a global so that each app instance and each
/// test starts with its own navigation state.
GoRouter createAppRouter() {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: kDebugMode,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        // Fades in over Splash.
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          transitionDuration: AppMotion.surfaceEnter,
          transitionsBuilder: (context, animation, _, child) => FadeTransition(
            opacity: animation.drive(CurveTween(curve: AppMotion.standard)),
            child: child,
          ),
          child: const WelcomeScreen(),
        ),
        // Nested, so that going back from either one returns to Welcome.
        routes: [
          GoRoute(
            path: AppRoutes.login,
            builder: (context, state) => ChangeNotifierProvider(
              create: (_) => LoginProvider(),
              child: const LoginScreen(),
            ),
            routes: [
              _googleAuthRoute(isSignUp: false),
              GoRoute(
                path: 'forgot-password',
                builder: (context, state) => ChangeNotifierProvider(
                  create: (_) => ForgotPasswordProvider(),
                  child: const ForgotPasswordScreen(),
                ),
                routes: [
                  GoRoute(
                    path: 'check-email',
                    // Opened directly, there is no address to show.
                    redirect: (context, state) =>
                        state.extra is String ? null : AppRoutes.forgotPassword,
                    builder: (context, state) => ChangeNotifierProvider(
                      create: (_) => CheckEmailProvider(),
                      child: CheckEmailScreen(email: state.extra! as String),
                    ),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.registration,
            builder: (context, state) => ChangeNotifierProvider(
              create: (_) => RegistrationProvider(),
              child: const RegistrationScreen(),
            ),
            // Nested, so that Registration keeps what was entered.
            routes: [
              _googleAuthRoute(isSignUp: true),
              GoRoute(
                path: 'verify-email',
                // Opened directly, there is no address to verify.
                redirect: (context, state) =>
                    state.extra is String ? null : AppRoutes.registration,
                builder: (context, state) => ChangeNotifierProvider(
                  create: (_) =>
                      EmailVerificationProvider(email: state.extra! as String),
                  child: const EmailVerificationScreen(),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

/// Nested under Login and Registration, so that each keeps what was entered.
GoRoute _googleAuthRoute({required bool isSignUp}) {
  return GoRoute(
    path: 'google',
    builder: (context, state) => ChangeNotifierProvider(
      create: (_) => GoogleAuthProvider(
        isSignUp: isSignUp,
        loginHint: state.extra as String?,
      ),
      child: const GoogleAuthScreen(),
    ),
  );
}

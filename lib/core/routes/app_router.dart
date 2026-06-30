import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/authentication/providers/auth_provider.dart';
import '../../features/chat/presentation/screens/chat_detail_screen.dart';
import '../../features/chat/presentation/screens/chat_list_screen.dart';
import '../../features/authentication/presentation/screens/forgot_password_screen.dart';
import '../../features/authentication/presentation/screens/login_screen.dart';
import '../../features/authentication/presentation/screens/otp_verification_screen.dart';
import '../../features/authentication/presentation/screens/register_screen.dart';
import '../../features/authentication/presentation/screens/reset_password_screen.dart';
import '../../features/authentication/presentation/screens/reset_success_screen.dart';
import '../../features/authentication/presentation/screens/splash_screen.dart';
import '../../features/flashcards/presentation/screens/flashcard_study_screen.dart';
import '../../features/flashcards/presentation/screens/flashcards_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/home/presentation/screens/main_shell_screen.dart';
import '../../features/notes/presentation/screens/note_editor_screen.dart';
import '../../features/notes/presentation/screens/notes_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/ocr/presentation/screens/ocr_result_screen.dart';
import '../../features/pdf/presentation/screens/pdf_reader_screen.dart';
import '../../features/planner/presentation/screens/planner_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/quiz/presentation/screens/quiz_result_screen.dart';
import '../../features/quiz/presentation/screens/quiz_screen.dart';
import '../../features/quiz/presentation/screens/quiz_session_screen.dart';
import '../../features/scanner/presentation/screens/scanner_preview_screen.dart';
import '../../features/scanner/presentation/screens/scanner_screen.dart';
import '../../features/settings/presentation/screens/about_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/subscription/presentation/screens/subscription_screen.dart';
import 'route_names.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

/// Application router with auth redirect and nested navigation.
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: RouteNames.splash,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final isInitial = authState.isInitialCheck;
      final isAuth = authState.isAuthenticated;
      final onboardingDone = authState.onboardingCompleted;
      final location = state.matchedLocation;

      if (isInitial) {
        return location == RouteNames.splash ? null : RouteNames.splash;
      }

      final authRoutes = {
        RouteNames.splash,
        RouteNames.onboarding,
        RouteNames.login,
        RouteNames.register,
        RouteNames.forgotPassword,
        RouteNames.otpVerification,
        RouteNames.resetPassword,
        RouteNames.resetSuccess,
      };

      if (!onboardingDone && location != RouteNames.onboarding) {
        return RouteNames.onboarding;
      }

      if (isAuth) {
        if (authRoutes.contains(location)) {
          return RouteNames.home;
        }
      } else {
        // If not authenticated, only allow access to auth routes (except splash)
        if (!authRoutes.contains(location) || location == RouteNames.splash) {
          return RouteNames.login;
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: RouteNames.splash,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: RouteNames.onboarding,
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(
        path: RouteNames.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: RouteNames.register,
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: RouteNames.forgotPassword,
        builder: (_, __) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: RouteNames.otpVerification,
        builder: (_, state) => OtpVerificationScreen(
          email: state.uri.queryParameters['email'] ?? '',
        ),
      ),
      GoRoute(
        path: RouteNames.resetPassword,
        builder: (_, state) => ResetPasswordScreen(
          email: state.uri.queryParameters['email'] ?? '',
        ),
      ),
      GoRoute(
        path: RouteNames.resetSuccess,
        builder: (_, __) => const ResetSuccessScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShellScreen(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.home,
                builder: (_, __) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.chat,
                builder: (_, __) => const ChatListScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (_, state) => ChatDetailScreen(
                      chatId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.notes,
                builder: (_, __) => const NotesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.planner,
                builder: (_, __) => const PlannerScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.profile,
                builder: (_, __) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: RouteNames.noteEditor,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => NoteEditorScreen(
          noteId: state.uri.queryParameters['id'],
        ),
      ),
      GoRoute(
        path: RouteNames.scanner,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const ScannerScreen(),
      ),
      GoRoute(
        path: RouteNames.scannerPreview,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => ScannerPreviewScreen(
          imagePath: state.extra as String? ?? '',
        ),
      ),

      GoRoute(
        path: RouteNames.ocrResult,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => OcrResultScreen(
          text: state.extra as String? ?? '',
        ),
      ),

      GoRoute(
        path: RouteNames.pdfReader,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => PdfReaderScreen(
          pdfId: state.pathParameters['id'] ?? 'demo',
        ),
      ),
      GoRoute(
        path: RouteNames.quiz,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const QuizScreen(),
      ),
      GoRoute(
        path: RouteNames.quizSession,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => QuizSessionScreen(
          categoryId: state.extra as String? ?? 'general',
        ),
      ),
      GoRoute(
        path: RouteNames.quizResult,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => QuizResultScreen(
          score: (state.extra as Map<String, dynamic>?)?['score'] as int? ?? 0,
          total: (state.extra as Map<String, dynamic>?)?['total'] as int? ?? 0,
        ),
      ),
      GoRoute(
        path: RouteNames.flashcards,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const FlashcardsScreen(),
      ),
      GoRoute(
        path: RouteNames.flashcardStudy,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => FlashcardStudyScreen(
          deckId: state.extra as String?,
        ),
      ),

      GoRoute(
        path: RouteNames.notifications,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const NotificationsScreen(),
      ),
      GoRoute(
        path: RouteNames.editProfile,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const EditProfileScreen(),
      ),
      GoRoute(
        path: RouteNames.settings,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const SettingsScreen(),
      ),
      GoRoute(
        path: RouteNames.about,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const AboutScreen(),
      ),
      GoRoute(
        path: RouteNames.subscription,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const SubscriptionScreen(),
      ),
    ],
  );
});

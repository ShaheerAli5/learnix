/// Named route paths for GoRouter.
abstract final class RouteNames {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const otpVerification = '/otp-verification';
  static const resetPassword = '/reset-password';
  static const resetSuccess = '/reset-success';

  static const home = '/home';
  static const chat = '/chat';
  static const chatDetail = '/chat/:id';
  static const notes = '/notes';
  static const noteDetail = '/notes/:id';
  static const noteEditor = '/notes/editor';
  static const scanner = '/scanner';
  static const scannerPreview = '/scanner/preview';
  static const ocrResult = '/ocr-result';
  static const pdfReader = '/pdf/:id';
  static const quiz = '/quiz';
  static const quizSession = '/quiz/session';
  static const quizResult = '/quiz/result';
  static const flashcards = '/flashcards';
  static const flashcardStudy = '/flashcards/study';
  static const planner = '/planner';
  static const notifications = '/notifications';
  static const profile = '/profile';
  static const editProfile = '/profile/edit';
  static const settings = '/settings';
  static const about = '/about';
  static const subscription = '/subscription';
}

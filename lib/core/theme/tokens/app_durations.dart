/// Animation duration tokens.
/// Keep animations under 300ms for responsiveness.
class AppDurations {
  AppDurations._();

  static const Duration instant = Duration(milliseconds: 50);
  static const Duration fast = Duration(milliseconds: 100);
  static const Duration normal = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 400);
  static const Duration verySlow = Duration(milliseconds: 600);

  // Page transitions
  static const Duration pageEnter = Duration(milliseconds: 300);
  static const Duration pageExit = Duration(milliseconds: 250);

  // Common micro-interactions
  static const Duration buttonPress = Duration(milliseconds: 100);
  static const Duration cardExpand = Duration(milliseconds: 250);
  static const Duration fadeIn = Duration(milliseconds: 200);
  static const Duration slideIn = Duration(milliseconds: 300);

  // Shimmer
  static const Duration shimmer = Duration(milliseconds: 1500);
}

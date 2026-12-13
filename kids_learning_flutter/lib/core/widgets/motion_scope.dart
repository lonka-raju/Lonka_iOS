import '../ui.dart';

/// Tells descendants whether to tone animations down. True when the user
/// enabled "Reduce motion" in the app or in the OS accessibility settings.
class MotionScope extends InheritedWidget {
  const MotionScope({super.key, required this.reduce, required super.child});

  final bool reduce;

  static bool reduceOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MotionScope>()?.reduce ??
      MediaQuery.maybeDisableAnimationsOf(context) ??
      false;

  @override
  bool updateShouldNotify(MotionScope oldWidget) => reduce != oldWidget.reduce;
}

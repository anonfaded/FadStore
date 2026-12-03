import 'package:animations/animations.dart';
import 'package:material_ui/material_ui.dart';

/// Standard enter/exit transition for content that replaces other content.
Widget fadeThroughTransition(
  Widget child,
  Animation<double> primaryAnimation,
  Animation<double> secondaryAnimation,
) {
  return FadeThroughTransition(
    animation: primaryAnimation,
    secondaryAnimation: secondaryAnimation,
    child: child,
  );
}

/// Standard lateral transition for moving between steps or pages.
Widget sharedAxisHorizontalTransition(
  Widget child,
  Animation<double> primaryAnimation,
  Animation<double> secondaryAnimation,
) {
  return SharedAxisTransition(
    animation: primaryAnimation,
    secondaryAnimation: secondaryAnimation,
    transitionType: SharedAxisTransitionType.horizontal,
    child: child,
  );
}

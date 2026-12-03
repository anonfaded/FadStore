import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../shared/widgets/motion.dart';
import 'transitions.dart';

CustomTransitionPage<void> fadeSlidePage({
  required Widget child,
  GoRouterState? state,
}) {
  return CustomTransitionPage<void>(
    key: state?.pageKey,
    child: child,
    transitionDuration: AppMotion.page,
    reverseTransitionDuration: AppMotion.normal,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppMotion.emphasizedCurve,
        reverseCurve: AppMotion.curve,
      );
      return sharedAxisHorizontalTransition(child, curved, secondaryAnimation);
    },
  );
}

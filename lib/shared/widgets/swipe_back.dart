import 'package:material_ui/material_ui.dart';

/// Horizontal swipe back for pushed pages.
///
/// Android's immersive edge gesture owns the screen edge, so this listens to a
/// horizontal drag anywhere on the page instead of only the first 32px.
class SwipeBack extends StatefulWidget {
  const SwipeBack({super.key, required this.child});

  final Widget child;

  @override
  State<SwipeBack> createState() => _SwipeBackState();
}

class _SwipeBackState extends State<SwipeBack> {
  double _distance = 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragUpdate: (details) => _distance += details.delta.dx,
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (_distance > 80 || velocity > 650) {
          Navigator.of(context).maybePop();
        }
        _distance = 0;
      },
      onHorizontalDragCancel: () => _distance = 0,
      child: widget.child,
    );
  }
}

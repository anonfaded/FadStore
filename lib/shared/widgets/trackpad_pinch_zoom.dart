import 'package:material_ui/material_ui.dart';

/// Scales the web canvas only for trackpad pinch gestures.
///
/// Two-finger scrolling is left alone, so the child scrollables keep their
/// normal pan/scroll behaviour.
class TrackpadPinchZoom extends StatefulWidget {
  const TrackpadPinchZoom({super.key, required this.child});

  final Widget child;

  @override
  State<TrackpadPinchZoom> createState() => _TrackpadPinchZoomState();
}

class _TrackpadPinchZoomState extends State<TrackpadPinchZoom> {
  double _scale = 1;
  double _baseScale = 1;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerPanZoomStart: (_) {
        _baseScale = _scale;
      },
      onPointerPanZoomUpdate: (event) {
        final next = (_baseScale * event.scale).clamp(1.0, 3.0);
        if ((next - _scale).abs() > 0.002) {
          setState(() => _scale = next);
        }
      },
      child: ClipRect(
        child: Transform.scale(
          scale: _scale,
          alignment: Alignment.center,
          child: widget.child,
        ),
      ),
    );
  }
}

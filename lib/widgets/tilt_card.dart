import 'package:flutter/material.dart';

/// A card that tilts in 3D toward the user's finger and springs back on
/// release — the signature "premium" interaction of the app.
///
/// Uses a raw [Listener] rather than pan gestures so it never steals
/// vertical drags from an enclosing scroll view: lists stay scrollable
/// while cards still respond to touch.
class TiltCard extends StatefulWidget {
  const TiltCard({
    super.key,
    required this.child,
    this.maxTilt = 0.10,
    this.scaleOnPress = 0.98,
    this.onTap,
  });

  final Widget child;

  /// Max rotation in radians at the card's edge.
  final double maxTilt;
  final double scaleOnPress;
  final VoidCallback? onTap;

  @override
  State<TiltCard> createState() => _TiltCardState();
}

class _TiltCardState extends State<TiltCard> {
  Offset _tilt = Offset.zero; // x,y in [-1, 1]
  bool _pressed = false;

  void _updateTilt(Offset localPosition, Size size) {
    if (size.isEmpty) return;
    final dx = (localPosition.dx / size.width) * 2 - 1;
    final dy = (localPosition.dy / size.height) * 2 - 1;
    setState(() {
      _tilt = Offset(dx.clamp(-1, 1), dy.clamp(-1, 1));
      _pressed = true;
    });
  }

  void _release() {
    if (!mounted) return;
    setState(() {
      _tilt = Offset.zero;
      _pressed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        return Listener(
          behavior: HitTestBehavior.deferToChild,
          onPointerDown: (e) => _updateTilt(e.localPosition, size),
          onPointerMove: (e) => _updateTilt(e.localPosition, size),
          onPointerUp: (_) => _release(),
          onPointerCancel: (_) => _release(),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            child: TweenAnimationBuilder<Offset>(
              tween: Tween(end: _tilt),
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              builder: (context, tilt, child) {
                final scale = _pressed ? widget.scaleOnPress : 1.0;
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.0012) // perspective
                    ..rotateX(-tilt.dy * widget.maxTilt)
                    ..rotateY(tilt.dx * widget.maxTilt)
                    ..scale(scale),
                  child: child,
                );
              },
              child: widget.child,
            ),
          ),
        );
      },
    );
  }
}

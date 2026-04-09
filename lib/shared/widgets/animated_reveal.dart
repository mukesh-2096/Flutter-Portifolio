import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:visibility_detector/visibility_detector.dart';

class AnimatedReveal extends StatefulWidget {
  const AnimatedReveal({
    super.key,
    required this.id,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 700),
    this.slideFrom = const Offset(0, 0.06),
  });

  final String id;
  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset slideFrom;

  @override
  State<AnimatedReveal> createState() => _AnimatedRevealState();
}

class _AnimatedRevealState extends State<AnimatedReveal> {
  bool _isVisible = false;

  void _onVisibilityChanged(VisibilityInfo info) {
    if (_isVisible) return;
    if (info.visibleFraction > 0.2) {
      setState(() {
        _isVisible = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: ValueKey(widget.id),
      onVisibilityChanged: _onVisibilityChanged,
      child: Animate(
        target: _isVisible ? 1 : 0,
        effects: [
          FadeEffect(
            begin: 0,
            end: 1,
            duration: widget.duration,
            delay: widget.delay,
            curve: Curves.easeOut,
          ),
          SlideEffect(
            begin: widget.slideFrom,
            end: Offset.zero,
            duration: widget.duration,
            delay: widget.delay,
            curve: Curves.easeOutCubic,
          ),
        ],
        child: widget.child,
      ),
    );
  }
}

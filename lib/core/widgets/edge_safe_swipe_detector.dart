import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// A [HorizontalDragGestureRecognizer] that refuses pointers starting within
/// the left/right platform system-back edge zones or while disabled/transitioning.
///
/// Crucially, rejecting inside [isPointerAllowed] prevents this recognizer from
/// entering Flutter's Gesture Arena at all—so iOS interactive edge-swipe back
/// (`CupertinoBackGestureDetector`) and Android system edge-back gestures never
/// compete with in-page horizontal swipe handlers.
class EdgeSafeHorizontalDragGestureRecognizer
    extends HorizontalDragGestureRecognizer {
  EdgeSafeHorizontalDragGestureRecognizer({
    super.debugOwner,
    super.supportedDevices,
    required this.leftEdgeExclusionPx,
    required this.rightEdgeExclusionPx,
    required this.viewportWidth,
    required this.isEnabled,
  });

  double leftEdgeExclusionPx;
  double rightEdgeExclusionPx;
  double viewportWidth;
  bool isEnabled;

  @override
  bool isPointerAllowed(PointerEvent event) {
    if (!isEnabled) return false;
    final x = event.position.dx;
    if (x <= leftEdgeExclusionPx) return false;
    if (viewportWidth > 0 && x >= viewportWidth - rightEdgeExclusionPx) {
      return false;
    }
    return super.isPointerAllowed(event);
  }
}

/// Edge-safe, route-lifecycle-aware horizontal swipe detector for touch devices.
///
/// Guarantees:
/// 1. Touches starting in left/right system gesture zones (Android edge-back &
///    iOS swipe-back) are rejected before entering the gesture arena.
/// 2. Only fires when the enclosing [ModalRoute] is current, not undergoing a
///    user pop gesture, and neither its primary nor secondary transition is
///    actively animating.
/// 3. Restricts recognition to [PointerDeviceKind.touch] so desktop/web mouse
///    drags cleanly select and copy text via [SelectionArea].
class EdgeSafeSwipeDetector extends StatefulWidget {
  const EdgeSafeSwipeDetector({
    super.key,
    required this.child,
    this.enabled = true,
    this.minEdgeExclusionPx = 44.0,
    this.velocityThreshold = 350.0,
    this.minSwipeDistancePx = 48.0,
    this.onSwipeLeft,
    this.onSwipeRight,
  });

  final Widget child;
  final bool enabled;
  final double minEdgeExclusionPx;
  final double velocityThreshold;
  final double minSwipeDistancePx;

  /// Invoked on a right-to-left touch swipe (e.g. Next Day / Next Month).
  final VoidCallback? onSwipeLeft;

  /// Invoked on a left-to-right touch swipe (e.g. Previous Day / Previous Month).
  final VoidCallback? onSwipeRight;

  @override
  State<EdgeSafeSwipeDetector> createState() => _EdgeSafeSwipeDetectorState();
}

class _EdgeSafeSwipeDetectorState extends State<EdgeSafeSwipeDetector> {
  ModalRoute<dynamic>? _route;
  double _dragAccumulatedDx = 0.0;
  bool _dragValid = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextRoute = ModalRoute.of(context);
    if (nextRoute != _route) {
      _detachRouteListeners();
      _route = nextRoute;
      _attachRouteListeners();
    }
  }

  void _attachRouteListeners() {
    _route?.animation?.addStatusListener(_onRouteAnimationStatusChanged);
    _route?.secondaryAnimation
        ?.addStatusListener(_onRouteAnimationStatusChanged);
  }

  void _detachRouteListeners() {
    _route?.animation?.removeStatusListener(_onRouteAnimationStatusChanged);
    _route?.secondaryAnimation
        ?.removeStatusListener(_onRouteAnimationStatusChanged);
  }

  void _onRouteAnimationStatusChanged(AnimationStatus status) {
    if (!mounted) return;
    if (status != AnimationStatus.completed &&
        status != AnimationStatus.dismissed) {
      _dragValid = false;
      _dragAccumulatedDx = 0.0;
    }
    setState(() {});
  }

  @override
  void dispose() {
    _detachRouteListeners();
    super.dispose();
  }

  bool get _isRouteSettledAndActive {
    if (!widget.enabled) return false;
    final route = _route;
    if (route == null) return true;
    if (!route.isCurrent) return false;
    if (route.popGestureInProgress) return false;
    final primary = route.animation;
    if (primary != null && primary.status != AnimationStatus.completed) {
      return false;
    }
    final secondary = route.secondaryAnimation;
    if (secondary != null && secondary.status != AnimationStatus.dismissed) {
      return false;
    }
    return true;
  }

  void _handleDragStart(DragStartDetails details) {
    _dragAccumulatedDx = 0.0;
    _dragValid = _isRouteSettledAndActive;
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    if (!_dragValid) return;
    if (!_isRouteSettledAndActive) {
      _dragValid = false;
      return;
    }
    _dragAccumulatedDx += details.delta.dx;
  }

  void _handleDragCancel() {
    _dragValid = false;
    _dragAccumulatedDx = 0.0;
  }

  void _handleDragEnd(DragEndDetails details) {
    final valid = _dragValid && _isRouteSettledAndActive;
    final totalDx = _dragAccumulatedDx;
    _dragValid = false;
    _dragAccumulatedDx = 0.0;
    if (!valid) return;

    final v = details.primaryVelocity ?? 0.0;
    if ((v < -widget.velocityThreshold || totalDx < -widget.minSwipeDistancePx) &&
        totalDx <= 0) {
      widget.onSwipeLeft?.call();
    } else if ((v > widget.velocityThreshold ||
            totalDx > widget.minSwipeDistancePx) &&
        totalDx >= 0) {
      widget.onSwipeRight?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final sysInsets = mq.systemGestureInsets;
    final leftExclusion =
        math.max(widget.minEdgeExclusionPx, sysInsets.left + 16.0);
    final rightExclusion =
        math.max(widget.minEdgeExclusionPx, sysInsets.right + 16.0);
    final screenW = mq.size.width;
    final active = _isRouteSettledAndActive;

    return RawGestureDetector(
      behavior: HitTestBehavior.translucent,
      gestures: <Type, GestureRecognizerFactory>{
        EdgeSafeHorizontalDragGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<
                EdgeSafeHorizontalDragGestureRecognizer>(
          () => EdgeSafeHorizontalDragGestureRecognizer(
            debugOwner: this,
            supportedDevices: const {PointerDeviceKind.touch},
            leftEdgeExclusionPx: leftExclusion,
            rightEdgeExclusionPx: rightExclusion,
            viewportWidth: screenW,
            isEnabled: active,
          ),
          (EdgeSafeHorizontalDragGestureRecognizer instance) {
            instance
              ..leftEdgeExclusionPx = leftExclusion
              ..rightEdgeExclusionPx = rightExclusion
              ..viewportWidth = screenW
              ..isEnabled = active
              ..onStart = _handleDragStart
              ..onUpdate = _handleDragUpdate
              ..onCancel = _handleDragCancel
              ..onEnd = _handleDragEnd;
          },
        ),
      },
      child: widget.child,
    );
  }
}

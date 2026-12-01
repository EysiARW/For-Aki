import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Entrance trajectory for varied kinetic typography (no two adjacent notes match).
enum NoteEntranceDirection {
  riseUp,
  glideFromLeft,
  glideFromRight,
  bloomIn,
}

/// GSAP-inspired easing curves and deterministic cinematic camera choreography.
///
/// Mirrors GSAP `expo.out`, `power4.out`, and `back.out` curves plus bang-motion's
/// motivated close-up-to-wide camera pull-back and subtle living camera breath.
final class MotionChoreography {
  const MotionChoreography._();

  /// GSAP `expo.out` equivalent: swift energetic launch settling silk-smoothly.
  static double expoOut(double t) {
    final double clamped = t.clamp(0.0, 1.0);
    if (clamped >= 1.0) return 1.0;
    return 1.0 - math.pow(2.0, -10.0 * clamped).toDouble();
  }

  /// GSAP `power4.out` equivalent: crisp deceleration for kinetic typography.
  static double power4Out(double t) {
    final double inv = 1.0 - t.clamp(0.0, 1.0);
    return 1.0 - inv * inv * inv * inv;
  }

  /// GSAP `power3.inOut` equivalent: weighted dolly camera pull-back curve.
  static double power3InOut(double t) {
    final double x = t.clamp(0.0, 1.0);
    if (x < 0.5) return 4.0 * x * x * x;
    final double inv = -2.0 * x + 2.0;
    return 1.0 - (inv * inv * inv) / 2.0;
  }

  /// GSAP `back.out(1.45)` equivalent: gentle organic petal unfurl overshoot.
  static double backOut(double t, {double overshoot = 1.45}) {
    final double x = t.clamp(0.0, 1.0);
    final double c3 = overshoot + 1.0;
    final double inv = x - 1.0;
    return 1.0 + c3 * inv * inv * inv + overshoot * inv * inv;
  }

  /// Computes deterministic cinematic camera scale for the whole bouquet world.
  ///
  /// Opens in a warm medium close-up (`1.20×`) framing the budding center wreath,
  /// then pulls back smoothly to Wide (`1.02×` overscan) as her portrait & outer
  /// bouquet bloom across the screen, finishing with an imperceptible living breath.
  static double cameraScale({
    required double bloomProgress,
    required double ambientTime,
    required bool reduceMotion,
  }) {
    if (reduceMotion) return 1.0;
    // Hold briefly on close-up while stems sprout, then glide smoothly to wide.
    final double pullT = ((bloomProgress - 0.10) / 0.56).clamp(0.0, 1.0);
    final double easedPull = power3InOut(pullT);
    final double shotScale = 1.20 - 0.18 * easedPull;

    // Ultra-subtle living breath once pulled back (never exposes edges due to overscan).
    final double breathWeight = easedPull;
    final double breath =
        math.sin(ambientTime * math.pi * 2) * 0.008 * breathWeight;
    return shotScale + breath;
  }

  /// Computes subtle living camera drift offset for organic film-like presence.
  static Offset cameraDrift({
    required double bloomProgress,
    required double ambientTime,
    required bool reduceMotion,
  }) {
    if (reduceMotion) return Offset.zero;
    final double settle = ((bloomProgress - 0.25) / 0.45).clamp(0.0, 1.0);
    final double angle = ambientTime * math.pi * 2;
    return Offset(
      math.sin(angle) * 2.8 * settle,
      math.cos(angle * 0.5) * 2.2 * settle,
    );
  }
}

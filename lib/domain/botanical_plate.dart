import 'package:flutter/material.dart';

/// Depth plane determining whether a botanical watercolor plate sits behind or
/// physically overlaps Aki's Polaroid corners.
enum BotanicalDepthPlane {
  backgroundBouquet,
  foregroundOverlap,
}

/// Immutable specification for one hand-painted transparent watercolor plate.
///
/// Each plate blooms from its natural botanical stem origin via an expanding
/// organic watercolor clip, subtle unfolding scale/angle, and gentle breeze sway.
@immutable
final class WatercolorPlateSpec {
  const WatercolorPlateSpec({
    required this.id,
    required this.assetPath,
    required this.rect,
    required this.plane,
    required this.startAt,
    required this.endAt,
    required this.bloomOrigin,
    this.baseRotation = 0.0,
    this.unfoldTwist = 0.07,
    this.swayAmplitude = 0.018,
    this.swayPhase = 0.0,
    this.flipHorizontal = false,
    this.parallaxFactor = 1.0,
    this.opacity = 1.0,
  });

  final String id;
  final String assetPath;
  final Rect rect;
  final BotanicalDepthPlane plane;
  final double startAt;
  final double endAt;

  /// Normalized alignment inside [rect] from which the watercolor bloom unfurls.
  final Alignment bloomOrigin;
  final double baseRotation;
  final double unfoldTwist;
  final double swayAmplitude;
  final double swayPhase;
  final bool flipHorizontal;
  final double parallaxFactor;
  final double opacity;

  double localProgress(double globalProgress) {
    if (globalProgress <= startAt) return 0.0;
    if (globalProgress >= endAt) return 1.0;
    final double span = endAt - startAt;
    if (span <= 0.0) return 1.0;
    return ((globalProgress - startAt) / span).clamp(0.0, 1.0);
  }
}

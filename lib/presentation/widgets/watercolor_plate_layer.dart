import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/botanical_plate.dart';
import '../../theme/motion_choreography.dart';

/// Renders one hand-painted transparent WebP botanical plate with an organic
/// watercolor-wash bloom reveal, unfolding pivot, and 60fps GPU breeze sway.
final class WatercolorPlateLayer extends StatelessWidget {
  const WatercolorPlateLayer({
    super.key,
    required this.spec,
    required this.bloomProgress,
    required this.ambientTime,
    required this.pointerParallax,
    required this.reduceMotion,
    required this.devicePixelRatio,
  });

  final WatercolorPlateSpec spec;
  final double bloomProgress;
  final double ambientTime;
  final Offset pointerParallax;
  final bool reduceMotion;
  final double devicePixelRatio;

  @override
  Widget build(BuildContext context) {
    final double raw = spec.localProgress(bloomProgress);
    if (raw <= 0.001) return const SizedBox.shrink();

    final double eased =
        reduceMotion ? 1.0 : MotionChoreography.expoOut(raw);
    final double elasticScale = reduceMotion
        ? 1.0
        : 0.80 + 0.20 * MotionChoreography.backOut(raw, overshoot: 1.25).clamp(0.0, 1.04);
    final double unfoldAngle =
        reduceMotion ? 0.0 : (1.0 - eased) * spec.unfoldTwist;
    final double sway = reduceMotion
        ? 0.0
        : math.sin(ambientTime * math.pi * 2 + spec.swayPhase) *
            spec.swayAmplitude *
            raw;
    final double totalAngle = spec.baseRotation + unfoldAngle + sway;
    final double opacity = (MotionChoreography.power4Out(raw) * spec.opacity)
        .clamp(0.0, 1.0);

    final double parallaxDx =
        reduceMotion ? 0.0 : pointerParallax.dx * 7.0 * spec.parallaxFactor;
    final double parallaxDy =
        reduceMotion ? 0.0 : pointerParallax.dy * 5.5 * spec.parallaxFactor;

    final int decodeWidth =
        (spec.rect.width * devicePixelRatio.clamp(1.0, 2.0)).round().clamp(256, 1200);

    Widget image = Image.asset(
      spec.assetPath,
      width: spec.rect.width,
      height: spec.rect.height,
      fit: BoxFit.contain,
      cacheWidth: decodeWidth,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
    );

    if (spec.flipHorizontal) {
      image = Transform.flip(flipX: true, child: image);
    }

    // Apply organic scalloped watercolor bloom clip ONLY while actively blooming;
    // once fully settled (>= 0.995), skip clipping completely for peak 60fps!
    if (!reduceMotion && raw < 0.995) {
      image = ClipPath(
        clipper: _OrganicWatercolorBloomClipper(
          progress: eased,
          origin: spec.bloomOrigin,
        ),
        child: image,
      );
    }

    return Positioned(
      left: spec.rect.left,
      top: spec.rect.top,
      width: spec.rect.width,
      height: spec.rect.height,
      child: IgnorePointer(
        child: RepaintBoundary(
          child: Transform.translate(
            offset: Offset(parallaxDx, parallaxDy),
            child: Opacity(
              opacity: opacity,
              child: Transform(
                alignment: spec.bloomOrigin,
                transform: Matrix4.identity()
                  ..rotateZ(totalAngle)
                  ..scaleByDouble(elasticScale, elasticScale, 1.0, 1.0),
                child: image,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Expanding scalloped organic path that mimics wet watercolor pigment blooming outward.
final class _OrganicWatercolorBloomClipper extends CustomClipper<Path> {
  const _OrganicWatercolorBloomClipper({
    required this.progress,
    required this.origin,
  });

  final double progress;
  final Alignment origin;

  @override
  Path getClip(Size size) {
    final Offset center = Offset(
      size.width * (0.5 + origin.x * 0.5),
      size.height * (0.5 + origin.y * 0.5),
    );
    final double maxR = math.sqrt(
          size.width * size.width + size.height * size.height,
        ) *
        1.08;
    final double r = maxR * (0.08 + 0.92 * progress);

    final Path path = Path();
    const int lobes = 28;
    for (int i = 0; i <= lobes; i++) {
      final double theta = (i / lobes) * math.pi * 2;
      final double organic = 1.0 +
          0.09 * math.sin(theta * 5 + 0.6) +
          0.05 * math.cos(theta * 7 - 0.9);
      final double px = center.dx + math.cos(theta) * r * organic;
      final double py = center.dy + math.sin(theta) * r * organic;
      if (i == 0) {
        path.moveTo(px, py);
      } else {
        path.lineTo(px, py);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant _OrganicWatercolorBloomClipper oldClipper) {
    return oldClipper.progress != progress || oldClipper.origin != origin;
  }
}

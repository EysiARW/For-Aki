import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'paper_and_petal_atlas.dart';

/// Immutable drifting watercolor petal specification.
@immutable
final class DriftingPetalSpec {
  const DriftingPetalSpec({
    required this.startFractionX,
    required this.phaseOffset,
    required this.scale,
    required this.driftAmplitude,
    required this.seed,
  });

  final double startFractionX;
  final double phaseOffset;
  final double scale;
  final double driftAmplitude;
  final int seed;

  static List<DriftingPetalSpec> generate({required bool isPortrait}) {
    final math.Random rng = math.Random(202604);
    final int count = isPortrait ? 10 : 16;
    return List<DriftingPetalSpec>.generate(count, (int i) {
      return DriftingPetalSpec(
        startFractionX: 0.05 + rng.nextDouble() * 0.90,
        phaseOffset: (i / count) + rng.nextDouble() * 0.06,
        scale: 0.62 + rng.nextDouble() * 0.44,
        driftAmplitude: 16.0 + rng.nextDouble() * 28.0,
        seed: 500 + i * 17,
      );
    }, growable: false);
  }
}

/// Interactive burst of fluttering painted pink petals spawned on tap or seal open.
@immutable
final class PetalBurst {
  const PetalBurst({
    required this.origin,
    required this.createdAtMs,
    required this.durationMs,
    required this.seed,
    this.petalCount = 7,
  });

  final Offset origin;
  final int createdAtMs;
  final int durationMs;
  final int seed;
  final int petalCount;

  double progressAt(int nowMs) {
    final double elapsed = (nowMs - createdAtMs).toDouble();
    if (elapsed <= 0) return 0.0;
    return (elapsed / durationMs).clamp(0.0, 1.0);
  }

  bool isExpiredAt(int nowMs) => nowMs - createdAtMs > durationMs;
}

/// Renders the cached cold-press cotton watercolor paper backdrop in 1 GPU quad.
final class WatercolorPaperPainter extends CustomPainter {
  const WatercolorPaperPainter({required this.atlas});

  final PaperAndPetalAtlas atlas;

  @override
  void paint(Canvas canvas, Size size) {
    if (atlas.isDisposed) return;
    final Rect src = Rect.fromLTWH(
      0,
      0,
      atlas.paperBackdrop.width.toDouble(),
      atlas.paperBackdrop.height.toDouble(),
    );
    canvas.drawImageRect(
      atlas.paperBackdrop,
      src,
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  @override
  bool shouldRepaint(covariant WatercolorPaperPainter oldDelegate) {
    return oldDelegate.atlas != atlas;
  }
}

/// Renders ambient drifting watercolor petals & tap petal bursts via GPU quads.
final class AmbientPetalsPainter extends CustomPainter {
  const AmbientPetalsPainter({
    required this.atlas,
    required this.petals,
    required this.bloomProgress,
    required this.ambientTime,
    required this.bursts,
    required this.clockMs,
  });

  final PaperAndPetalAtlas atlas;
  final List<DriftingPetalSpec> petals;
  final double bloomProgress;
  final double ambientTime;
  final List<PetalBurst> bursts;
  final int clockMs;

  @override
  void paint(Canvas canvas, Size size) {
    if (atlas.isDisposed) return;

    final double ambientAppear = ((bloomProgress - 0.18) / 0.30).clamp(0.0, 1.0);
    if (ambientAppear > 0.01) {
      for (final DriftingPetalSpec p in petals) {
        final double cycle = (ambientTime + p.phaseOffset) % 1.0;
        final double edgeFade = math.sin(cycle * math.pi).clamp(0.0, 1.0);
        final double opacity = ambientAppear * edgeFade * 0.72;
        if (opacity <= 0.02) continue;

        final double x = size.width * p.startFractionX +
            math.sin(cycle * math.pi * 2 + p.seed) * p.driftAmplitude;
        final double y = -36.0 + cycle * (size.height + 72.0);
        final double spin =
            cycle * math.pi * 2 * (p.seed.isEven ? 1.0 : -1.0) + p.seed * 0.4;
        _drawPetalQuad(
          canvas: canvas,
          seed: p.seed,
          center: Offset(x, y),
          angle: spin,
          scale: p.scale,
          opacity: opacity,
        );
      }
    }

    for (final PetalBurst burst in bursts) {
      final double t = burst.progressAt(clockMs);
      if (t <= 0.0 || t >= 1.0) continue;
      final double ease = 1.0 - math.pow(1.0 - t, 3.0).toDouble();
      final double opacity = (1.0 - t).clamp(0.0, 1.0) * 0.90;
      final math.Random rng = math.Random(burst.seed);

      for (int i = 0; i < burst.petalCount; i++) {
        final double angle =
            (i / burst.petalCount) * math.pi * 2 + (rng.nextDouble() - 0.5) * 0.5;
        final double maxDist = 42.0 + rng.nextDouble() * 54.0;
        final double dist = maxDist * ease;
        final double gravityY = t * t * 24.0;
        final Offset pos = Offset(
          burst.origin.dx + math.cos(angle) * dist,
          burst.origin.dy + math.sin(angle) * dist + gravityY,
        );
        _drawPetalQuad(
          canvas: canvas,
          seed: burst.seed + i * 7,
          center: pos,
          angle: angle + t * 2.2 * (i.isEven ? 1.0 : -1.0),
          scale: (0.72 + rng.nextDouble() * 0.42) * (0.65 + 0.35 * ease),
          opacity: opacity,
        );
      }
    }
  }

  void _drawPetalQuad({
    required Canvas canvas,
    required int seed,
    required Offset center,
    required double angle,
    required double scale,
    required double opacity,
  }) {
    final img = atlas.petalForSeed(seed);
    const double logicalSize = 44.0;
    final double drawSize = logicalSize * scale;
    final double half = drawSize * 0.5;
    final Rect src = Rect.fromLTWH(
      0,
      0,
      img.width.toDouble(),
      img.height.toDouble(),
    );
    final Rect dst = Rect.fromLTWH(-half, -half, drawSize, drawSize);
    final Paint paint = Paint()
      ..filterQuality = FilterQuality.low
      ..color = Color.fromRGBO(255, 255, 255, opacity);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    canvas.drawImageRect(img, src, dst, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant AmbientPetalsPainter oldDelegate) {
    return oldDelegate.ambientTime != ambientTime ||
        oldDelegate.bloomProgress != bloomProgress ||
        oldDelegate.atlas != atlas ||
        oldDelegate.bursts.length != bursts.length ||
        (bursts.isNotEmpty && oldDelegate.clockMs != clockMs);
  }
}

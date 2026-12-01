import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/bouquet_palette.dart';

/// Pre-baked GPU texture cache for cold-press watercolor paper & drifting petals.
///
/// Bakes paper tooth fibers, soft blush damp-paper washes, and hand-brushed
/// loose petals once into GPU `ui.Image` textures so runtime frames draw pure
/// textured quads with zero per-frame blurs or shader allocations.
final class PaperAndPetalAtlas {
  PaperAndPetalAtlas._({
    required this.viewport,
    required this.pixelRatio,
    required this.paperBackdrop,
    required this.petalSprites,
  });

  final Size viewport;
  final double pixelRatio;
  final ui.Image paperBackdrop;
  final List<ui.Image> petalSprites;

  bool _disposed = false;
  bool get isDisposed => _disposed;

  static PaperAndPetalAtlas bake({
    required Size viewport,
    required double devicePixelRatio,
  }) {
    final double dpr = devicePixelRatio.clamp(1.0, 2.0);
    final Size safe = Size(
      math.max(viewport.width, 320.0),
      math.max(viewport.height, 480.0),
    );

    final ui.Image backdrop = _bakeImage(
      logicalWidth: safe.width,
      logicalHeight: safe.height,
      dpr: dpr,
      paint: _paintColdPressPaper,
    );

    final List<ui.Image> petals = <ui.Image>[
      _bakePetalSprite(
        dpr: dpr,
        base: BouquetPalette.petalMid,
        tip: BouquetPalette.petalCream,
        notched: false,
        seed: 41,
      ),
      _bakePetalSprite(
        dpr: dpr,
        base: BouquetPalette.petalDeep,
        tip: BouquetPalette.petalSoft,
        notched: true,
        seed: 73,
      ),
      _bakePetalSprite(
        dpr: dpr,
        base: const Color(0xFFF6A6C1),
        tip: BouquetPalette.petalCream,
        notched: false,
        seed: 109,
      ),
    ];

    return PaperAndPetalAtlas._(
      viewport: safe,
      pixelRatio: dpr,
      paperBackdrop: backdrop,
      petalSprites: petals,
    );
  }

  ui.Image petalForSeed(int seed) => petalSprites[seed.abs() % petalSprites.length];

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    paperBackdrop.dispose();
    for (final ui.Image img in petalSprites) {
      img.dispose();
    }
  }

  static ui.Image _bakeImage({
    required double logicalWidth,
    required double logicalHeight,
    required double dpr,
    required void Function(Canvas canvas, Size size) paint,
  }) {
    final int pxW = math.max(1, (logicalWidth * dpr).round());
    final int pxH = math.max(1, (logicalHeight * dpr).round());
    final ui.PictureRecorder rec = ui.PictureRecorder();
    final Canvas canvas = Canvas(rec);
    canvas.scale(dpr, dpr);
    paint(canvas, Size(logicalWidth, logicalHeight));
    final ui.Picture pic = rec.endRecording();
    final ui.Image img = pic.toImageSync(pxW, pxH);
    pic.dispose();
    return img;
  }

  static void _paintColdPressPaper(Canvas canvas, Size size) {
    final Rect bounds = Offset.zero & size;
    final Offset center = Offset(size.width * 0.5, size.height * 0.46);
    final double radius = math.max(size.width, size.height) * 0.80;

    // Warm off-white cotton watercolor paper base wash.
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          radius,
          const <Color>[
            BouquetPalette.paperCenter,
            BouquetPalette.paperMid,
            BouquetPalette.paperEdge,
          ],
          const <double>[0.0, 0.62, 1.0],
        ),
    );

    // Subtle damp-paper blush tint clouds soaking into opposite corners.
    final List<(Offset, double, Color)> washes = <(Offset, double, Color)>[
      (
        Offset(size.width * 0.16, size.height * 0.18),
        size.shortestSide * 0.44,
        const Color(0x18F7BDD2),
      ),
      (
        Offset(size.width * 0.84, size.height * 0.22),
        size.shortestSide * 0.42,
        const Color(0x15F9C8D9),
      ),
      (
        Offset(size.width * 0.48, size.height * 0.58),
        size.shortestSide * 0.46,
        const Color(0x14FCE2EB),
      ),
      (
        Offset(size.width * 0.18, size.height * 0.84),
        size.shortestSide * 0.40,
        const Color(0x16F5B6CB),
      ),
    ];

    for (final (Offset pos, double r, Color color) in washes) {
      canvas.drawCircle(
        pos,
        r,
        Paint()
          ..shader = ui.Gradient.radial(
            pos,
            r,
            <Color>[color, color.withValues(alpha: 0.0)],
          ),
      );
    }

    // Authentic cold-press cotton paper tooth & subtle organic fibers.
    final math.Random rng = math.Random(20261202);
    final Paint warmTooth = Paint()..color = BouquetPalette.paperFiberWarm;
    final Paint lightTooth = Paint()..color = BouquetPalette.paperFiberLight;
    final Paint fiberStroke = Paint()
      ..color = const Color(0x108B6C63)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 240; i++) {
      final double x = rng.nextDouble() * size.width;
      final double y = rng.nextDouble() * size.height;
      final double r = 0.6 + rng.nextDouble() * 1.5;
      canvas.drawCircle(Offset(x, y), r, i.isEven ? warmTooth : lightTooth);
    }
    for (int i = 0; i < 42; i++) {
      final double x = rng.nextDouble() * size.width;
      final double y = rng.nextDouble() * size.height;
      final double len = 4.0 + rng.nextDouble() * 10.0;
      final double angle = rng.nextDouble() * math.pi;
      canvas.drawLine(
        Offset(x, y),
        Offset(x + math.cos(angle) * len, y + math.sin(angle) * len),
        fiberStroke,
      );
    }
  }

  static ui.Image _bakePetalSprite({
    required double dpr,
    required Color base,
    required Color tip,
    required bool notched,
    required int seed,
  }) {
    const double size = 44.0;
    return _bakeImage(
      logicalWidth: size,
      logicalHeight: size,
      dpr: dpr,
      paint: (Canvas canvas, Size _) {
        final math.Random rng = math.Random(seed);
        const double len = 24.0;
        const double width = 15.0;
        final double skew = (rng.nextDouble() - 0.5) * 3.0;

        canvas.save();
        canvas.translate(10.0, size * 0.5);

        final Path path = Path()
          ..moveTo(0, 0)
          ..cubicTo(len * 0.25, -width * 0.65, len * 0.78, -width * 0.70 + skew, len * 0.96, -width * 0.14 + skew)
          ..quadraticBezierTo(notched ? len * 0.84 : len * 0.99, skew * 0.6, len * 0.96, width * 0.16 + skew)
          ..cubicTo(len * 0.74, width * 0.68 + skew, len * 0.24, width * 0.58, 0, 0)
          ..close();

        // Watercolor soft pigment bleed baked once into the sprite.
        canvas.drawPath(
          path,
          Paint()
            ..color = base.withValues(alpha: 0.22)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
        );
        canvas.drawPath(
          path,
          Paint()
            ..shader = ui.Gradient.linear(
              Offset.zero,
              Offset(len, skew),
              <Color>[
                base.withValues(alpha: 0.86),
                tip.withValues(alpha: 0.76),
              ],
            ),
        );
        // Fine botanical ink rim & vein matching the hand-painted plates.
        canvas.drawPath(
          path,
          Paint()
            ..color = const Color(0x458A3457)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.75,
        );

        canvas.restore();
      },
    );
  }
}

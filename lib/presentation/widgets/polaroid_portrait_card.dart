import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/bouquet_content.dart';
import '../../painting/doodle_ink_painter.dart';
import '../../theme/bouquet_palette.dart';
import '../../theme/motion_choreography.dart';

/// Tactile tilted cream Polaroid print of Aki held down with blush washi tape.
///
/// Designed to sit naturally beneath overlapping foreground watercolor rose
/// clusters (`cluster_left` & `cluster_right`) for genuine scrapbook depth.
final class PolaroidPortraitCard extends StatelessWidget {
  const PolaroidPortraitCard({
    super.key,
    required this.portrait,
    required this.rect,
    required this.tiltRadians,
    required this.revealProgress,
    required this.ambientTime,
    required this.pointerParallax,
    required this.reduceMotion,
    required this.devicePixelRatio,
  });

  final PortraitSpec portrait;
  final Rect rect;
  final double tiltRadians;
  final double revealProgress;
  final double ambientTime;
  final Offset pointerParallax;
  final bool reduceMotion;
  final double devicePixelRatio;

  @override
  Widget build(BuildContext context) {
    final double clamped = revealProgress.clamp(0.0, 1.0);
    if (clamped <= 0.001) return const SizedBox.shrink();

    final double eased =
        reduceMotion ? 1.0 : MotionChoreography.backOut(clamped, overshoot: 1.22).clamp(0.0, 1.04);
    final double opacity =
        reduceMotion ? 1.0 : MotionChoreography.expoOut(clamped).clamp(0.0, 1.0);
    final double dropInY = reduceMotion ? 0.0 : (1.0 - eased) * 20.0;
    final double scale = reduceMotion ? 1.0 : 0.88 + 0.12 * eased;
    final double gentleRock = reduceMotion
        ? 0.0
        : math.sin(ambientTime * math.pi * 2 + 0.5) * 0.009 * clamped;
    final double tapeProgress = reduceMotion
        ? 1.0
        : MotionChoreography.expoOut(((clamped - 0.36) / 0.64).clamp(0.0, 1.0));

    final double sidePad = (rect.width * 0.062).clamp(10.0, 16.0);
    final double topPad = (rect.width * 0.065).clamp(10.0, 17.0);
    final double bottomChin = (rect.height * 0.195).clamp(36.0, 56.0);
    final double photoW = rect.width - sidePad * 2;
    final double photoH = rect.height - topPad - bottomChin;
    final int decodeW =
        (photoW * devicePixelRatio.clamp(1.0, 2.0)).round().clamp(256, 720);

    final double parallaxDx = reduceMotion ? 0.0 : pointerParallax.dx * 8.0;
    final double parallaxDy = reduceMotion ? 0.0 : pointerParallax.dy * 6.5;

    return Positioned(
      left: rect.left,
      top: rect.top,
      width: rect.width,
      height: rect.height,
      child: Semantics(
        image: true,
        label: portrait.semanticLabel,
        child: RepaintBoundary(
          child: Transform.translate(
            offset: Offset(parallaxDx, parallaxDy + dropInY),
            child: Opacity(
              opacity: opacity,
              child: Transform.rotate(
                angle: tiltRadians + gentleRock,
                child: Transform.scale(
                  scale: scale,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      // Cream archival Polaroid card with physical contact shadow.
                      Container(
                        width: rect.width,
                        height: rect.height,
                        decoration: BoxDecoration(
                          color: BouquetPalette.polaroidPaper,
                          borderRadius: BorderRadius.circular(3.5),
                          border: Border.all(
                            color: BouquetPalette.polaroidBorder,
                            width: 1.0,
                          ),
                          boxShadow: const <BoxShadow>[
                            BoxShadow(
                              color: BouquetPalette.polaroidShadowAmbient,
                              blurRadius: 24,
                              spreadRadius: 1,
                              offset: Offset(0, 14),
                            ),
                            BoxShadow(
                              color: BouquetPalette.polaroidShadowContact,
                              blurRadius: 7,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: <Widget>[
                            Padding(
                              padding: EdgeInsets.fromLTRB(
                                sidePad,
                                topPad,
                                sidePad,
                                0,
                              ),
                              child: SizedBox(
                                width: photoW,
                                height: photoH,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: BouquetPalette.paperMid,
                                    border: Border.all(
                                      color: const Color(0x185C3A45),
                                      width: 0.75,
                                    ),
                                  ),
                                  child: ClipRect(
                                    child: Image.asset(
                                      portrait.assetPath,
                                      fit: BoxFit.cover,
                                      alignment: portrait.alignment,
                                      cacheWidth: decodeW,
                                      filterQuality: FilterQuality.medium,
                                      gaplessPlayback: true,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Center(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Text(
                                      portrait.polaroidCaption,
                                      style: TextStyle(
                                        fontFamily:
                                            BouquetPalette.handwritingFont,
                                        fontSize: (rect.width * 0.105)
                                            .clamp(19.0, 26.0),
                                        fontWeight: FontWeight.w600,
                                        color: BouquetPalette.polaroidCaptionInk,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CustomPaint(
                                        painter: SketchyHeartPainter(
                                          color: BouquetPalette.inkSoftPink,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Translucent blush washi tape holding the top-left corner.
                      Positioned(
                        top: -11,
                        left: -14,
                        child: Opacity(
                          opacity: tapeProgress,
                          child: Transform.rotate(
                            angle: -0.56,
                            child: Transform.scale(
                              scaleX: 0.65 + 0.35 * tapeProgress,
                              child: const _WashiTapeStrip(width: 64, height: 20),
                            ),
                          ),
                        ),
                      ),

                      // Translucent blush washi tape holding the top-right corner.
                      Positioned(
                        top: -10,
                        right: -14,
                        child: Opacity(
                          opacity: tapeProgress,
                          child: Transform.rotate(
                            angle: 0.50,
                            child: Transform.scale(
                              scaleX: 0.65 + 0.35 * tapeProgress,
                              child: const _WashiTapeStrip(width: 58, height: 19),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Semi-translucent torn-edge pink washi tape strip.
final class _WashiTapeStrip extends StatelessWidget {
  const _WashiTapeStrip({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(painter: _WashiTapePainter()),
    );
  }
}

final class _WashiTapePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Subtle hand-torn serrated left and right tape edges.
    final Path strip = Path()
      ..moveTo(3, 0)
      ..lineTo(w - 3, 0)
      ..lineTo(w, h * 0.28)
      ..lineTo(w - 2.5, h * 0.56)
      ..lineTo(w, h * 0.82)
      ..lineTo(w - 2, h)
      ..lineTo(2, h)
      ..lineTo(0, h * 0.74)
      ..lineTo(2.5, h * 0.44)
      ..lineTo(0, h * 0.18)
      ..close();

    canvas.drawPath(strip, Paint()..color = BouquetPalette.washiTapeBase);

    // Delicate diagonal rose-blush stationery pattern stripes across the tape.
    canvas.save();
    canvas.clipPath(strip);
    final Paint stripe = Paint()
      ..color = BouquetPalette.washiTapeStripe
      ..strokeWidth = 3.0;
    for (double x = -h; x < w + h; x += 10.0) {
      canvas.drawLine(Offset(x, h), Offset(x + h * 0.7, 0), stripe);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _WashiTapePainter oldDelegate) => false;
}

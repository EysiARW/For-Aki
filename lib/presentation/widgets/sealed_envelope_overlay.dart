import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../painting/doodle_ink_painter.dart';
import '../../theme/bouquet_palette.dart';
import '../../theme/motion_choreography.dart';

/// Tactile 1-tap sealed cotton stationery envelope with pressed pink wax heart seal.
///
/// Holds the canvas in serene anticipation until Aki taps (guaranteeing zero
/// missed animation frames during web engine startup), then folds open and
/// glides away as the full-screen pink watercolor bouquet blooms.
final class SealedEnvelopeOverlay extends StatefulWidget {
  const SealedEnvelopeOverlay({
    super.key,
    required this.recipientText,
    required this.openProgress,
    required this.onOpen,
  });

  final String recipientText;
  final double openProgress;
  final void Function(Offset sealCenter) onOpen;

  @override
  State<SealedEnvelopeOverlay> createState() => _SealedEnvelopeOverlayState();
}

final class _SealedEnvelopeOverlayState extends State<SealedEnvelopeOverlay> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final double t = widget.openProgress.clamp(0.0, 1.0);
    if (t >= 0.995) return const SizedBox.shrink();

    // Stage 1 (0..0.48): wax seal pops & top flap hinges open smoothly.
    // Stage 2 (0.30..1.0): entire envelope glides downward & dissolves smoothly.
    final double flapOpenT = MotionChoreography.expoOut((t / 0.48).clamp(0.0, 1.0));
    final double dismissT =
        MotionChoreography.power3InOut(((t - 0.28) / 0.72).clamp(0.0, 1.0));
    final double opacity = (1.0 - dismissT).clamp(0.0, 1.0);
    final double slideY = dismissT * 74.0;
    final double envelopeScale =
        (_pressed ? 0.97 : (_hovered ? 1.015 : 1.0)) * (1.0 - dismissT * 0.06);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double envW = (constraints.maxWidth * 0.76).clamp(248.0, 344.0);
        final double envH = envW * 0.68;
        final Offset sealCenter = Offset(
          constraints.maxWidth * 0.5,
          constraints.maxHeight * 0.5,
        );

        return IgnorePointer(
          ignoring: t > 0.01,
          child: Opacity(
            opacity: opacity,
            child: Center(
              child: Transform.translate(
                offset: Offset(0, slideY),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Semantics(
                      button: true,
                      label: '${widget.recipientText}. Tap to open the pink bouquet.',
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        onEnter: (_) => setState(() => _hovered = true),
                        onExit: (_) => setState(() {
                          _hovered = false;
                          _pressed = false;
                        }),
                        child: GestureDetector(
                          onTapDown: (_) => setState(() => _pressed = true),
                          onTapCancel: () => setState(() => _pressed = false),
                          onTapUp: (_) {
                            setState(() => _pressed = false);
                            widget.onOpen(sealCenter);
                          },
                          child: AnimatedScale(
                            scale: envelopeScale,
                            duration: const Duration(milliseconds: 120),
                            curve: Curves.easeOut,
                            child: SizedBox(
                              width: envW,
                              height: envH,
                              child: Stack(
                                clipBehavior: Clip.none,
                                alignment: Alignment.center,
                                children: <Widget>[
                                  // Envelope body + inner blush liner + bottom folds.
                                  CustomPaint(
                                    size: Size(envW, envH),
                                    painter: _EnvelopeBodyPainter(),
                                  ),

                                  // Handwritten "for aki" nestled cleanly below the wax seal.
                                  Positioned(
                                    bottom: envH * 0.105,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        Text(
                                          widget.recipientText,
                                          style: const TextStyle(
                                            fontFamily:
                                                BouquetPalette.handwritingFont,
                                            fontSize: 30,
                                            fontWeight: FontWeight.w600,
                                            color: BouquetPalette.inkHeroRose,
                                            letterSpacing: 0.6,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        const SizedBox(
                                          width: 15,
                                          height: 15,
                                          child: CustomPaint(
                                            painter: SketchyHeartPainter(
                                              color: BouquetPalette.inkSoftPink,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Hinged triangular top flap folding open in 3D perspective.
                                  Positioned(
                                    top: 0,
                                    left: 0,
                                    right: 0,
                                    height: envH * 0.56,
                                    child: Transform(
                                      alignment: Alignment.topCenter,
                                      transform: Matrix4.identity()
                                        ..setEntry(3, 2, 0.0018)
                                        ..rotateX(-flapOpenT * math.pi * 0.88),
                                      child: CustomPaint(
                                        size: Size(envW, envH * 0.56),
                                        painter: _EnvelopeFlapPainter(),
                                      ),
                                    ),
                                  ),

                                  // Pressed pink wax seal with embossed heart.
                                  Positioned(
                                    top: envH * 0.48 - 27,
                                    child: Opacity(
                                      opacity: (1.0 - flapOpenT * 1.4).clamp(0.0, 1.0),
                                      child: Transform.scale(
                                        scale: 1.0 + flapOpenT * 0.22,
                                        child: const SizedBox(
                                          width: 54,
                                          height: 54,
                                          child: CustomPaint(
                                            painter: _WaxHeartSealPainter(),
                                          ),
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
                    const SizedBox(height: 22),
                    Opacity(
                      opacity: (1.0 - t * 2.5).clamp(0.0, 1.0),
                      child: const Text(
                        'tap to open',
                        style: TextStyle(
                          fontFamily: BouquetPalette.serifWhisperFont,
                          fontStyle: FontStyle.italic,
                          fontSize: 17,
                          letterSpacing: 0.9,
                          color: BouquetPalette.inkReplayMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

final class _EnvelopeBodyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final RRect card = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(6),
    );

    // Warm layered stationery drop shadow on the watercolor paper.
    canvas.drawRRect(
      card.shift(const Offset(0, 14)),
      Paint()
        ..color = BouquetPalette.polaroidShadowAmbient
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    canvas.drawRRect(
      card.shift(const Offset(0, 4)),
      Paint()
        ..color = BouquetPalette.polaroidShadowContact
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    // Blush pink envelope inner liner revealed as the top flap opens.
    canvas.drawRRect(card, Paint()..color = BouquetPalette.envelopeInnerLiner);

    // Side & bottom folded cotton paper flaps.
    final Path leftWing = Path()
      ..moveTo(0, 4)
      ..lineTo(size.width * 0.48, size.height * 0.52)
      ..lineTo(0, size.height - 4)
      ..close();
    final Path rightWing = Path()
      ..moveTo(size.width, 4)
      ..lineTo(size.width * 0.52, size.height * 0.52)
      ..lineTo(size.width, size.height - 4)
      ..close();
    final Path bottomFlap = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width * 0.50, size.height * 0.46)
      ..lineTo(size.width, size.height)
      ..close();

    final Paint paperBody = Paint()..color = BouquetPalette.envelopeBody;
    final Paint bottomPaper = Paint()..color = BouquetPalette.envelopeFlap;
    final Paint crease = Paint()
      ..color = BouquetPalette.envelopeCrease
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.save();
    canvas.clipRRect(card);
    canvas.drawPath(leftWing, paperBody);
    canvas.drawPath(rightWing, paperBody);
    canvas.drawPath(leftWing, crease);
    canvas.drawPath(rightWing, crease);
    canvas.drawPath(bottomFlap, bottomPaper);
    canvas.drawPath(bottomFlap, crease);
    canvas.restore();

    canvas.drawRRect(
      card,
      Paint()
        ..color = BouquetPalette.polaroidBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
  }

  @override
  bool shouldRepaint(covariant _EnvelopeBodyPainter oldDelegate) => false;
}

final class _EnvelopeFlapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Path flap = Path()
      ..moveTo(2, 0)
      ..lineTo(size.width - 2, 0)
      ..lineTo(size.width * 0.50, size.height * 0.94)
      ..close();

    canvas.drawPath(
      flap.shift(const Offset(0, 4)),
      Paint()
        ..color = const Color(0x1E6B3A49)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawPath(flap, Paint()..color = BouquetPalette.envelopeFlap);
    canvas.drawPath(
      flap,
      Paint()
        ..color = BouquetPalette.envelopeCrease
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
  }

  @override
  bool shouldRepaint(covariant _EnvelopeFlapPainter oldDelegate) => false;
}

final class _WaxHeartSealPainter extends CustomPainter {
  const _WaxHeartSealPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double r = size.shortestSide * 0.46;

    // Organic hand-pressed wax silhouette (slightly imperfect, not a raw circle).
    final Path waxPath = Path();
    const int pts = 24;
    for (int i = 0; i <= pts; i++) {
      final double theta = (i / pts) * math.pi * 2;
      final double wobble =
          1.0 + 0.055 * math.sin(theta * 3 + 0.4) + 0.03 * math.cos(theta * 5);
      final double x = center.dx + math.cos(theta) * r * wobble;
      final double y = center.dy + math.sin(theta) * r * wobble;
      if (i == 0) {
        waxPath.moveTo(x, y);
      } else {
        waxPath.lineTo(x, y);
      }
    }
    waxPath.close();

    canvas.drawPath(
      waxPath.shift(const Offset(0, 3)),
      Paint()
        ..color = const Color(0x30581D34)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawPath(waxPath, Paint()..color = BouquetPalette.waxSealOuter);

    // Pressed inner wax rim & warm specular lip.
    canvas.drawCircle(
      center,
      r * 0.76,
      Paint()..color = BouquetPalette.waxSealInner,
    );
    canvas.drawCircle(
      center,
      r * 0.76,
      Paint()
        ..color = BouquetPalette.waxSealRim
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Embossed center heart stamp.
    final double hs = r * 0.62;
    final Path heart = Path()
      ..moveTo(center.dx, center.dy + hs * 0.54)
      ..cubicTo(
        center.dx - hs * 0.85,
        center.dy + hs * 0.02,
        center.dx - hs * 0.76,
        center.dy - hs * 0.68,
        center.dx,
        center.dy - hs * 0.24,
      )
      ..cubicTo(
        center.dx + hs * 0.76,
        center.dy - hs * 0.68,
        center.dx + hs * 0.85,
        center.dy + hs * 0.02,
        center.dx,
        center.dy + hs * 0.54,
      )
      ..close();

    canvas.drawPath(
      heart.shift(const Offset(0, 1)),
      Paint()..color = BouquetPalette.waxSealRim.withValues(alpha: 0.7),
    );
    canvas.drawPath(
      heart,
      Paint()..color = BouquetPalette.waxSealHighlight,
    );
  }

  @override
  bool shouldRepaint(covariant _WaxHeartSealPainter oldDelegate) => false;
}

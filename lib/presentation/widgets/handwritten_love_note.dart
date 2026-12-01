import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/bouquet_content.dart';
import '../../layout/scatter_layout_strategy.dart';
import '../../painting/doodle_ink_painter.dart';
import '../../theme/bouquet_palette.dart';
import '../../theme/motion_choreography.dart';

/// Handwritten rose-pink love note inked directly onto textured watercolor paper.
///
/// No synthetic cloudy halo pillows—uses unified typography hierarchy, word-by-word
/// GSAP `power4.out` ink stagger, and optional playful hand-drawn boyfriend ink arrows.
final class HandwrittenLoveNote extends StatelessWidget {
  const HandwrittenLoveNote({
    super.key,
    required this.placement,
    required this.bloomProgress,
    required this.ambientTime,
    required this.reduceMotion,
  });

  final LoveNotePlacement placement;
  final double bloomProgress;
  final double ambientTime;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final double start = placement.message.revealDelay;
    const double span = 0.15;
    final double raw = ((bloomProgress - start) / span).clamp(0.0, 1.0);
    if (raw <= 0.001) return const SizedBox.shrink();

    final TextStyle style =
        placement.message.resolveStyle(placement.baseFontSize);
    final double gentleFloatY = reduceMotion
        ? 0.0
        : math.sin(ambientTime * math.pi * 2 + placement.floatPhase) * 2.6 * raw;
    final double gentleFloatX = reduceMotion
        ? 0.0
        : math.cos(ambientTime * math.pi * 2 + placement.floatPhase * 0.8) *
            1.4 *
            raw;

    final double accentT = reduceMotion
        ? 1.0
        : MotionChoreography.expoOut(((raw - 0.44) / 0.56).clamp(0.0, 1.0));
    final NoteDoodleAccent doodle = placement.message.doodle;

    return Positioned(
      left: placement.center.dx - placement.maxWidth * 0.5,
      top: placement.center.dy - 96.0,
      width: placement.maxWidth,
      height: 192.0,
      child: IgnorePointer(
        child: RepaintBoundary(
          child: Center(
            child: Transform.translate(
              offset: Offset(gentleFloatX, gentleFloatY),
              child: Transform.rotate(
                angle: placement.tiltRadians,
                child: Semantics(
                  label: placement.message.text,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (doodle == NoteDoodleAccent.arrowUpLeftToPortrait &&
                          placement.showDirectionalArrow &&
                          accentT > 0.01)
                        Align(
                          alignment: const Alignment(-0.35, 0),
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: SizedBox(
                              width: 74,
                              height: 36,
                              child: CustomPaint(
                                painter: SketchyArrowPainter(
                                  progress: accentT,
                                  color: BouquetPalette.inkDoodlePink,
                                  pointUpLeft: true,
                                ),
                              ),
                            ),
                          ),
                        ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          Flexible(child: _buildKineticText(raw, style)),
                          if (doodle == NoteDoodleAccent.arrowRightToPortrait &&
                              placement.showDirectionalArrow &&
                              accentT > 0.01)
                            Padding(
                              padding: const EdgeInsets.only(left: 8, top: 4),
                              child: SizedBox(
                                width: 68,
                                height: 32,
                                child: CustomPaint(
                                  painter: SketchyArrowPainter(
                                    progress: accentT,
                                    color: BouquetPalette.inkDoodlePink,
                                    pointUpLeft: false,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (doodle == NoteDoodleAccent.brushUnderline &&
                          accentT > 0.01)
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: SizedBox(
                            width: math.min(placement.maxWidth * 0.56, 176),
                            height: 6,
                            child: CustomPaint(
                              painter: SketchyUnderlinePainter(
                                progress: accentT,
                                color: placement.message.color,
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

  Widget _buildKineticText(double raw, TextStyle style) {
    if (reduceMotion || raw >= 0.999) {
      return Text(
        placement.message.text,
        textAlign: TextAlign.center,
        softWrap: true,
        style: style,
      );
    }

    final List<String> words = placement.message.words;
    final int count = words.length;
    final NoteEntranceDirection dir = placement.message.entranceDirection;

    return ExcludeSemantics(
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: style.fontSize != null ? style.fontSize! * 0.24 : 6.0,
        runSpacing: 2.0,
        children: List<Widget>.generate(count, (int i) {
          final double wordStart = count <= 1 ? 0.0 : (i / count) * 0.42;
          final double wordSpan = 1.0 - wordStart;
          final double wordT = ((raw - wordStart) / wordSpan).clamp(0.0, 1.0);
          final double eased = MotionChoreography.power4Out(wordT);
          final double opacity = wordT.clamp(0.0, 1.0);

          final Offset offset = switch (dir) {
            NoteEntranceDirection.riseUp => Offset(0, (1.0 - eased) * 16.0),
            NoteEntranceDirection.glideFromLeft =>
              Offset(-(1.0 - eased) * 18.0, (1.0 - eased) * 3.0),
            NoteEntranceDirection.glideFromRight =>
              Offset((1.0 - eased) * 18.0, (1.0 - eased) * 3.0),
            NoteEntranceDirection.bloomIn => Offset(0, (1.0 - eased) * 7.0),
          };
          final double scale = dir == NoteEntranceDirection.bloomIn
              ? 0.86 +
                  0.14 *
                      MotionChoreography.backOut(wordT, overshoot: 1.25)
                          .clamp(0.0, 1.04)
              : 0.95 + 0.05 * eased;

          return Opacity(
            opacity: opacity,
            child: Transform.translate(
              offset: offset,
              child: Transform.scale(
                scale: scale,
                child: Text(words[i], style: style),
              ),
            ),
          );
        }),
      ),
    );
  }
}

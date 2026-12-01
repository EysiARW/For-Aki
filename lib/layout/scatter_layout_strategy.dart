import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../domain/bouquet_content.dart';

/// Resolved responsive coordinates, tilt, and typography sizing for one love note.
@immutable
final class LoveNotePlacement {
  const LoveNotePlacement({
    required this.message,
    required this.center,
    required this.maxWidth,
    required this.baseFontSize,
    required this.tiltRadians,
    required this.floatPhase,
    required this.showDirectionalArrow,
  });

  final LoveMessage message;
  final Offset center;
  final double maxWidth;
  final double baseFontSize;
  final double tiltRadians;
  final double floatPhase;
  final bool showDirectionalArrow;
}

/// Polymorphic layout strategy placing notes in open paper pockets around the Polaroid.
abstract class ScatterLayoutStrategy {
  const ScatterLayoutStrategy();

  factory ScatterLayoutStrategy.forViewport(Size viewport) {
    return viewport.aspectRatio < 0.92
        ? const PortraitScatterStrategy()
        : const LandscapeScatterStrategy();
  }

  List<LoveNotePlacement> computePlacements({
    required Size viewport,
    required Rect polaroidSafeZone,
    required List<LoveMessage> messages,
    required EdgeInsets safePadding,
  });

  @protected
  Offset resolveSafeCenter({
    required Offset desired,
    required Size viewport,
    required Rect polaroidSafeZone,
    required double noteWidth,
    required double noteHeight,
    required EdgeInsets safePadding,
  }) {
    final double minX = safePadding.left + noteWidth * 0.5 + 14.0;
    final double maxX =
        viewport.width - safePadding.right - noteWidth * 0.5 - 14.0;
    final double minY = safePadding.top + noteHeight * 0.5 + 14.0;
    final double maxY =
        viewport.height - safePadding.bottom - noteHeight * 0.5 - 14.0;

    double x = maxX > minX ? desired.dx.clamp(minX, maxX) : viewport.width * 0.5;
    double y = maxY > minY ? desired.dy.clamp(minY, maxY) : viewport.height * 0.5;

    final Offset pCenter = polaroidSafeZone.center;
    final double exclusionX =
        polaroidSafeZone.width * 0.5 + noteWidth * 0.36 + 10.0;
    final double exclusionY =
        polaroidSafeZone.height * 0.5 + noteHeight * 0.52 + 10.0;
    final double dx = x - pCenter.dx;
    final double dy = y - pCenter.dy;
    final double normSq = (dx * dx) / (exclusionX * exclusionX) +
        (dy * dy) / (exclusionY * exclusionY);

    if (normSq < 1.0) {
      final double angle =
          (dx == 0 && dy == 0) ? -math.pi / 2 : math.atan2(dy, dx);
      x = pCenter.dx + math.cos(angle) * exclusionX * 1.04;
      y = pCenter.dy + math.sin(angle) * exclusionY * 1.04;
      if (maxX > minX) x = x.clamp(minX, maxX);
      if (maxY > minY) y = y.clamp(minY, maxY);
    }

    return Offset(x, y);
  }
}

/// Editorial open-paper desktop/tablet scatter flanking the Polaroid & bouquet.
final class LandscapeScatterStrategy extends ScatterLayoutStrategy {
  const LandscapeScatterStrategy();

  static const List<({double fx, double fy, double tiltDeg})> _anchors = [
    (fx: 0.24, fy: 0.13, tiltDeg: -2.8),  // i love you so so much my baby
    (fx: 0.68, fy: 0.12, tiltDeg: 1.8),   // love na love kita aki (+ underline)
    (fx: 0.175, fy: 0.42, tiltDeg: -3.0), // super pretty mo baby (+ arrow)
    (fx: 0.84, fy: 0.56, tiltDeg: 2.2),   // mahal na mahal kita, love love ko
    (fx: 0.175, fy: 0.68, tiltDeg: 2.6),  // miss na miss na kitaaaa
    (fx: 0.27, fy: 0.89, tiltDeg: -1.4),  // i miss you so so much baby
    (fx: 0.78, fy: 0.75, tiltDeg: -2.6),  // crush na crush kita (+ arrow)
    (fx: 0.48, fy: 0.075, tiltDeg: -1.6), // mwuaaa mwuaaaa
    (fx: 0.72, fy: 0.27, tiltDeg: 4.5),   // mwuaaaa
    (fx: 0.71, fy: 0.89, tiltDeg: 2.4),   // mwaaa mwaaa
    (fx: 0.12, fy: 0.28, tiltDeg: -10.0), // 😘
    (fx: 0.11, fy: 0.55, tiltDeg: 9.0),   // 😚
  ];

  @override
  List<LoveNotePlacement> computePlacements({
    required Size viewport,
    required Rect polaroidSafeZone,
    required List<LoveMessage> messages,
    required EdgeInsets safePadding,
  }) {
    final double baseFont =
        (viewport.shortestSide * 0.034).clamp(18.0, 29.0);
    final double maxNoteWidth = (viewport.width * 0.34).clamp(220.0, 420.0);
    final double estHeight = baseFont * 2.0;

    return List<LoveNotePlacement>.generate(messages.length, (int i) {
      final anchor = _anchors[i % _anchors.length];
      final LoveMessage msg = messages[i];
      final Offset raw = Offset(
        viewport.width * anchor.fx,
        viewport.height * anchor.fy,
      );
      final double noteWidth = msg.voice == LoveNoteVoice.emojiKiss
          ? 76.0
          : (msg.text.length > 30
              ? (viewport.width * 0.24).clamp(210.0, 310.0)
              : (msg.text.length <= 16
                  ? (viewport.width * 0.18).clamp(140.0, 230.0)
                  : maxNoteWidth));
      final Offset safe = resolveSafeCenter(
        desired: raw,
        viewport: viewport,
        polaroidSafeZone: polaroidSafeZone,
        noteWidth: noteWidth * 0.74,
        noteHeight: estHeight,
        safePadding: safePadding,
      );
      return LoveNotePlacement(
        message: msg,
        center: safe,
        maxWidth: noteWidth,
        baseFontSize: baseFont,
        tiltRadians: anchor.tiltDeg * math.pi / 180.0,
        floatPhase: i * 0.95,
        showDirectionalArrow: viewport.width >= 820.0,
      );
    });
  }
}

/// Balanced vertical editorial scatter for mobile phones and portrait tablets.
final class PortraitScatterStrategy extends ScatterLayoutStrategy {
  const PortraitScatterStrategy();

  // Scattered across open upper & lower cream paper pockets around Polaroid & ribbon.
  static const List<({double fx, double fy, double tiltDeg})> _anchors = [
    (fx: 0.43, fy: 0.135, tiltDeg: -2.0), // i love you so so much my baby
    (fx: 0.61, fy: 0.205, tiltDeg: 1.6),  // love na love kita aki
    (fx: 0.37, fy: 0.275, tiltDeg: -1.8), // super pretty mo baby
    (fx: 0.50, fy: 0.715, tiltDeg: 1.4),  // mahal na mahal kita, love love ko
    (fx: 0.29, fy: 0.775, tiltDeg: -2.0), // miss na miss na kitaaaa
    (fx: 0.56, fy: 0.835, tiltDeg: 1.6),  // i miss you so so much baby
    (fx: 0.31, fy: 0.895, tiltDeg: -1.5), // crush na crush kita
    (fx: 0.77, fy: 0.775, tiltDeg: 2.2),  // mwuaaa mwuaaaa
    (fx: 0.47, fy: 0.068, tiltDeg: -2.2), // mwuaaaa
    (fx: 0.70, fy: 0.895, tiltDeg: 2.0),  // mwaaa mwaaa
    (fx: 0.16, fy: 0.205, tiltDeg: -9.0), // 😘
    (fx: 0.84, fy: 0.275, tiltDeg: 9.0),  // 😚
  ];

  @override
  List<LoveNotePlacement> computePlacements({
    required Size viewport,
    required Rect polaroidSafeZone,
    required List<LoveMessage> messages,
    required EdgeInsets safePadding,
  }) {
    final double baseFont = math
        .min(viewport.width * 0.049, viewport.height * 0.0255)
        .clamp(15.0, 22.0);
    final double maxNoteWidth = (viewport.width * 0.82).clamp(210.0, 340.0);
    final double estHeight = baseFont * 1.85;

    final EdgeInsets padded = safePadding.copyWith(
      top: safePadding.top + 12.0,
      bottom: safePadding.bottom + 28.0,
    );

    return List<LoveNotePlacement>.generate(messages.length, (int i) {
      final anchor = _anchors[i % _anchors.length];
      final LoveMessage msg = messages[i];
      final Offset raw = Offset(
        viewport.width * anchor.fx,
        viewport.height * anchor.fy,
      );
      final double noteWidth = msg.voice == LoveNoteVoice.emojiKiss
          ? 56.0
          : (msg.text.length <= 15
              ? (viewport.width * 0.44).clamp(130.0, 190.0)
              : maxNoteWidth);
      final Offset safe = resolveSafeCenter(
        desired: raw,
        viewport: viewport,
        polaroidSafeZone: polaroidSafeZone,
        noteWidth: noteWidth * 0.68,
        noteHeight: estHeight,
        safePadding: padded,
      );
      return LoveNotePlacement(
        message: msg,
        center: safe,
        maxWidth: noteWidth,
        baseFontSize: baseFont,
        tiltRadians: anchor.tiltDeg * math.pi / 180.0,
        floatPhase: i * 0.85,
        showDirectionalArrow: false,
      );
    });
  }
}

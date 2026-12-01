import 'package:flutter/material.dart';

/// Immutable visual tokens for the handcrafted off-white watercolor stationery theme.
final class BouquetPalette {
  const BouquetPalette._();

  // Warm cold-press cotton watercolor paper (off-white, never sterile #FFFFFF).
  static const Color paperCenter = Color(0xFFFCF9F4);
  static const Color paperMid = Color(0xFFF7F1E8);
  static const Color paperEdge = Color(0xFFEEE4D8);
  static const Color paperFiberWarm = Color(0x168E7368);
  static const Color paperFiberLight = Color(0x45FFFFFF);

  // Tactile Polaroid print stock & translucent blush washi tape.
  static const Color polaroidPaper = Color(0xFFFFFEFA);
  static const Color polaroidBorder = Color(0xFFE7DDD2);
  static const Color polaroidShadowAmbient = Color(0x1F5E3843);
  static const Color polaroidShadowContact = Color(0x28472531);
  static const Color washiTapeBase = Color(0xB8F5C4D4);
  static const Color washiTapeStripe = Color(0x4AD97C9D);
  static const Color polaroidCaptionInk = Color(0xFFB35076);

  // Sealed stationery envelope & pressed rose wax heart seal.
  static const Color envelopeBody = Color(0xFFFAF3EC);
  static const Color envelopeFlap = Color(0xFFFDF8F3);
  static const Color envelopeInnerLiner = Color(0xFFF6D9E3);
  static const Color envelopeCrease = Color(0x33B07F8D);
  static const Color waxSealOuter = Color(0xFFD65E8A);
  static const Color waxSealInner = Color(0xFFE2799F);
  static const Color waxSealRim = Color(0xFFC04875);
  static const Color waxSealHighlight = Color(0x66FFE8F0);

  // Rose-pink fountain pen & watercolor ink tones readable directly on cream paper.
  static const Color inkHeroRose = Color(0xFFC04170);
  static const Color inkSoftPink = Color(0xFFCF5583);
  static const Color inkDeepBlush = Color(0xFFB33866);
  static const Color inkWhisperPink = Color(0xFFD66892);
  static const Color inkDoodlePink = Color(0xFFC44C7A);
  static const Color inkReplayMuted = Color(0xFF9C516D);

  // Drifting & tap-burst watercolor petal pigments.
  static const Color petalDeep = Color(0xFFDB4B82);
  static const Color petalMid = Color(0xFFF28CB3);
  static const Color petalSoft = Color(0xFFFBCFE8);
  static const Color petalCream = Color(0xFFFFF5F9);

  // Shared motion tokens.
  static const Duration envelopeOpenDuration = Duration(milliseconds: 620);
  static const Duration totalBloomDuration = Duration(milliseconds: 4800);
  static const Duration ambientCycleDuration = Duration(seconds: 18);
  static const Duration tapBurstDuration = Duration(milliseconds: 1200);

  // Unified editorial typography (one handwriting voice + one delicate serif whisper).
  static const String handwritingFont = 'Caveat';
  static const String serifWhisperFont = 'CormorantInfant';
}

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'botanical_plate.dart';

/// Immutable layout blueprint describing the asymmetric bouquet & Polaroid stage.
@immutable
final class BouquetComposition {
  BouquetComposition({
    required this.viewport,
    required this.polaroidRect,
    required this.polaroidTiltRadians,
    required List<WatercolorPlateSpec> plates,
  })  : backgroundPlates = List<WatercolorPlateSpec>.unmodifiable(
          plates.where(
            (WatercolorPlateSpec p) =>
                p.plane == BotanicalDepthPlane.backgroundBouquet,
          ),
        ),
        foregroundPlates = List<WatercolorPlateSpec>.unmodifiable(
          plates.where(
            (WatercolorPlateSpec p) =>
                p.plane == BotanicalDepthPlane.foregroundOverlap,
          ),
        );

  final Size viewport;
  final Rect polaroidRect;
  final double polaroidTiltRadians;
  final List<WatercolorPlateSpec> backgroundPlates;
  final List<WatercolorPlateSpec> foregroundPlates;

  /// Safe exclusion zone covering the Polaroid plus its overlapping corner roses.
  Rect get polaroidSafeZone => polaroidRect.inflate(26.0);
}

/// Composes an asymmetric hand-tied watercolor bouquet & Polaroid centerpiece.
///
/// Deliberately avoids mirror symmetry or rigid rings—mimicking an editorial
/// botanical florist layout with generous off-white breathing space for notes.
final class BouquetComposer {
  const BouquetComposer();

  static const String mainBouquetAsset =
      'assets/images/botanical/bouquet_main.webp';
  static const String sprayBranchAsset =
      'assets/images/botanical/spray_branch.webp';
  static const String clusterLeftAsset =
      'assets/images/botanical/cluster_left.webp';
  static const String clusterRightAsset =
      'assets/images/botanical/cluster_right.webp';

  BouquetComposition compose(Size viewport) {
    final double w = math.max(viewport.width, 320.0);
    final double h = math.max(viewport.height, 480.0);
    final bool isPortrait = viewport.aspectRatio < 0.92;

    return isPortrait
        ? _composePortrait(Size(w, h))
        : _composeLandscape(Size(w, h));
  }

  BouquetComposition _composeLandscape(Size size) {
    final double w = size.width;
    final double h = size.height;
    final double short = math.min(w, h);

    // Tactile tilted Polaroid print anchored slightly above exact vertical center
    // so the blush silk ribbon bow of the main bouquet breathes gracefully below it.
    final double polaroidW = (short * 0.295).clamp(196.0, 268.0);
    final double polaroidH = polaroidW * 1.21;
    final Offset polaroidCenter = Offset(w * 0.50, h * 0.455);
    final Rect polaroidRect = Rect.fromCenter(
      center: polaroidCenter,
      width: polaroidW,
      height: polaroidH,
    );

    final double mainBouquetSize = (short * 0.94).clamp(520.0, 860.0);
    final double upperSpraySize = (short * 0.56).clamp(320.0, 510.0);
    final double cornerLeftSize = (short * 0.42).clamp(240.0, 390.0);
    final double cornerBottomRightSize = (short * 0.44).clamp(250.0, 410.0);

    // Foreground overlapping rose clusters sized relative to the Polaroid print.
    final double fgLeftSize = polaroidW * 0.92;
    final double fgRightSize = polaroidW * 0.80;

    final List<WatercolorPlateSpec> plates = <WatercolorPlateSpec>[
      // 1. Grand asymmetric hand-tied ribbon bouquet rising behind & beneath her Polaroid.
      WatercolorPlateSpec(
        id: 'main_bouquet',
        assetPath: mainBouquetAsset,
        rect: Rect.fromCenter(
          center: Offset(w * 0.495, h * 0.575),
          width: mainBouquetSize,
          height: mainBouquetSize,
        ),
        plane: BotanicalDepthPlane.backgroundBouquet,
        startAt: 0.0,
        endAt: 0.44,
        bloomOrigin: const Alignment(0.0, 0.52),
        baseRotation: -0.04,
        unfoldTwist: -0.06,
        swayAmplitude: 0.012,
        swayPhase: 0.0,
        parallaxFactor: 0.55,
      ),

      // 2. Asymmetric trailing sakura & rosebud branch sweeping out toward upper-right.
      WatercolorPlateSpec(
        id: 'upper_right_spray',
        assetPath: sprayBranchAsset,
        rect: Rect.fromCenter(
          center: Offset(w * 0.875, h * 0.21),
          width: upperSpraySize,
          height: upperSpraySize,
        ),
        plane: BotanicalDepthPlane.backgroundBouquet,
        startAt: 0.14,
        endAt: 0.52,
        bloomOrigin: const Alignment(-0.55, 0.55),
        baseRotation: 0.06,
        unfoldTwist: 0.08,
        swayAmplitude: 0.020,
        swayPhase: 1.4,
        parallaxFactor: 0.72,
      ),

      // 3. Soft blush rosebud sprig tucking into the far upper-left corner.
      WatercolorPlateSpec(
        id: 'upper_left_sprig',
        assetPath: clusterRightAsset,
        rect: Rect.fromCenter(
          center: Offset(w * 0.095, h * 0.155),
          width: cornerLeftSize,
          height: cornerLeftSize,
        ),
        plane: BotanicalDepthPlane.backgroundBouquet,
        startAt: 0.18,
        endAt: 0.54,
        bloomOrigin: const Alignment(-0.5, -0.4),
        baseRotation: -0.35,
        unfoldTwist: -0.07,
        swayAmplitude: 0.018,
        swayPhase: 2.6,
        flipHorizontal: true,
        parallaxFactor: 0.65,
        opacity: 0.90,
      ),

      // 4. Lower-left lush peony cluster anchoring the bottom-left paper edge.
      WatercolorPlateSpec(
        id: 'lower_left_cluster',
        assetPath: clusterLeftAsset,
        rect: Rect.fromCenter(
          center: Offset(w * 0.09, h * 0.85),
          width: cornerBottomRightSize,
          height: cornerBottomRightSize,
        ),
        plane: BotanicalDepthPlane.backgroundBouquet,
        startAt: 0.20,
        endAt: 0.56,
        bloomOrigin: const Alignment(-0.4, 0.4),
        baseRotation: 0.04,
        unfoldTwist: -0.06,
        swayAmplitude: 0.016,
        swayPhase: 3.8,
        parallaxFactor: 0.78,
        opacity: 0.92,
      ),

      // 5. FOREGROUND: Lush pink peony & coral roses physically overlapping
      //    the bottom-left corner of Aki's Polaroid print!
      WatercolorPlateSpec(
        id: 'polaroid_fg_bottom_left',
        assetPath: clusterLeftAsset,
        rect: Rect.fromCenter(
          center: Offset(
            polaroidRect.left + polaroidW * 0.14,
            polaroidRect.bottom - polaroidH * 0.10,
          ),
          width: fgLeftSize,
          height: fgLeftSize,
        ),
        plane: BotanicalDepthPlane.foregroundOverlap,
        startAt: 0.30,
        endAt: 0.62,
        bloomOrigin: const Alignment(-0.25, 0.25),
        baseRotation: -0.06,
        unfoldTwist: -0.08,
        swayAmplitude: 0.015,
        swayPhase: 0.8,
        parallaxFactor: 1.25,
      ),

      // 7. FOREGROUND: Delicate rose, buds & eucalyptus sprig physically hugging
      //    the top-right corner of Aki's Polaroid print!
      WatercolorPlateSpec(
        id: 'polaroid_fg_top_right',
        assetPath: clusterRightAsset,
        rect: Rect.fromCenter(
          center: Offset(
            polaroidRect.right - polaroidW * 0.10,
            polaroidRect.top + polaroidH * 0.12,
          ),
          width: fgRightSize,
          height: fgRightSize,
        ),
        plane: BotanicalDepthPlane.foregroundOverlap,
        startAt: 0.34,
        endAt: 0.66,
        bloomOrigin: const Alignment(0.25, -0.25),
        baseRotation: 0.05,
        unfoldTwist: 0.08,
        swayAmplitude: 0.016,
        swayPhase: 2.1,
        parallaxFactor: 1.28,
      ),
    ];

    return BouquetComposition(
      viewport: size,
      polaroidRect: polaroidRect,
      polaroidTiltRadians: -2.4 * math.pi / 180.0,
      plates: plates,
    );
  }

  BouquetComposition _composePortrait(Size size) {
    final double w = size.width;
    final double h = size.height;

    final double polaroidW = math.min(w * 0.50, h * 0.24).clamp(168.0, 232.0);
    final double polaroidH = polaroidW * 1.21;
    final Offset polaroidCenter = Offset(w * 0.50, h * 0.465);
    final Rect polaroidRect = Rect.fromCenter(
      center: polaroidCenter,
      width: polaroidW,
      height: polaroidH,
    );

    final double mainBouquetSize = math.min(w * 0.96, h * 0.50);
    final double topSpraySize = w * 0.52;
    final double bottomClusterSize = w * 0.46;
    final double fgLeftSize = polaroidW * 0.80;
    final double fgRightSize = polaroidW * 0.72;

    final List<WatercolorPlateSpec> plates = <WatercolorPlateSpec>[
      // 1. Hand-tied pink ribbon bouquet cradling Aki's Polaroid cleanly above lower notes.
      WatercolorPlateSpec(
        id: 'main_bouquet_mobile',
        assetPath: mainBouquetAsset,
        rect: Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.495),
          width: mainBouquetSize,
          height: mainBouquetSize,
        ),
        plane: BotanicalDepthPlane.backgroundBouquet,
        startAt: 0.0,
        endAt: 0.44,
        bloomOrigin: const Alignment(0.0, 0.50),
        baseRotation: -0.02,
        unfoldTwist: -0.05,
        swayAmplitude: 0.011,
        swayPhase: 0.0,
        parallaxFactor: 0.5,
      ),

      // 2. Asymmetric trailing sakura branch sweeping across the far top-right edge.
      WatercolorPlateSpec(
        id: 'top_right_spray_mobile',
        assetPath: sprayBranchAsset,
        rect: Rect.fromCenter(
          center: Offset(w * 0.86, h * 0.055),
          width: topSpraySize,
          height: topSpraySize,
        ),
        plane: BotanicalDepthPlane.backgroundBouquet,
        startAt: 0.14,
        endAt: 0.52,
        bloomOrigin: const Alignment(0.5, -0.5),
        baseRotation: 0.10,
        unfoldTwist: 0.07,
        swayAmplitude: 0.017,
        swayPhase: 1.2,
        parallaxFactor: 0.7,
        opacity: 0.88,
      ),

      // 3. Soft rosebud accent tucked into top-left paper corner.
      WatercolorPlateSpec(
        id: 'top_left_sprig_mobile',
        assetPath: clusterRightAsset,
        rect: Rect.fromCenter(
          center: Offset(w * 0.10, h * 0.07),
          width: bottomClusterSize * 0.86,
          height: bottomClusterSize * 0.86,
        ),
        plane: BotanicalDepthPlane.backgroundBouquet,
        startAt: 0.18,
        endAt: 0.54,
        bloomOrigin: const Alignment(-0.5, -0.5),
        baseRotation: -0.28,
        unfoldTwist: -0.06,
        swayAmplitude: 0.016,
        swayPhase: 2.3,
        flipHorizontal: true,
        parallaxFactor: 0.65,
        opacity: 0.85,
      ),

      // 4. Lower-left soft peony cluster framing the bottom paper margin.
      WatercolorPlateSpec(
        id: 'bottom_left_mobile',
        assetPath: clusterLeftAsset,
        rect: Rect.fromCenter(
          center: Offset(w * 0.10, h * 0.93),
          width: bottomClusterSize,
          height: bottomClusterSize,
        ),
        plane: BotanicalDepthPlane.backgroundBouquet,
        startAt: 0.22,
        endAt: 0.58,
        bloomOrigin: const Alignment(-0.4, 0.4),
        baseRotation: 0.04,
        unfoldTwist: -0.06,
        swayAmplitude: 0.015,
        swayPhase: 3.4,
        parallaxFactor: 0.72,
        opacity: 0.88,
      ),

      // 5. FOREGROUND: Peony & roses overlapping bottom-left corner of Polaroid.
      WatercolorPlateSpec(
        id: 'polaroid_fg_bottom_left_mobile',
        assetPath: clusterLeftAsset,
        rect: Rect.fromCenter(
          center: Offset(
            polaroidRect.left + polaroidW * 0.12,
            polaroidRect.bottom - polaroidH * 0.08,
          ),
          width: fgLeftSize,
          height: fgLeftSize,
        ),
        plane: BotanicalDepthPlane.foregroundOverlap,
        startAt: 0.30,
        endAt: 0.62,
        bloomOrigin: const Alignment(-0.25, 0.25),
        baseRotation: -0.05,
        unfoldTwist: -0.07,
        swayAmplitude: 0.014,
        swayPhase: 0.9,
        parallaxFactor: 1.2,
      ),

      // 6. FOREGROUND: Rose & eucalyptus sprig hugging top-right corner of Polaroid.
      WatercolorPlateSpec(
        id: 'polaroid_fg_top_right_mobile',
        assetPath: clusterRightAsset,
        rect: Rect.fromCenter(
          center: Offset(
            polaroidRect.right - polaroidW * 0.08,
            polaroidRect.top + polaroidH * 0.12,
          ),
          width: fgRightSize,
          height: fgRightSize,
        ),
        plane: BotanicalDepthPlane.foregroundOverlap,
        startAt: 0.34,
        endAt: 0.66,
        bloomOrigin: const Alignment(0.25, -0.25),
        baseRotation: 0.04,
        unfoldTwist: 0.07,
        swayAmplitude: 0.015,
        swayPhase: 2.0,
        parallaxFactor: 1.2,
      ),
    ];

    return BouquetComposition(
      viewport: size,
      polaroidRect: polaroidRect,
      polaroidTiltRadians: -2.2 * math.pi / 180.0,
      plates: plates,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../domain/botanical_plate.dart';
import '../domain/bouquet_composition.dart';
import '../domain/bouquet_content.dart';
import '../layout/scatter_layout_strategy.dart';
import '../painting/ambient_petals_painter.dart';
import '../painting/paper_and_petal_atlas.dart';
import '../theme/bouquet_palette.dart';
import '../theme/motion_choreography.dart';
import 'bouquet_stage_controller.dart';
import 'widgets/handwritten_love_note.dart';
import 'widgets/polaroid_portrait_card.dart';
import 'widgets/sealed_envelope_overlay.dart';
import 'widgets/subtle_replay_note.dart';
import 'widgets/watercolor_plate_layer.dart';

/// Full-screen handcrafted watercolor pink bouquet & Polaroid letter for Aki.
///
/// Opens on textured cream paper with a 1-tap sealed blush envelope (so all
/// watercolor textures are pre-decoded before frame 0), then blooms an
/// asymmetric hand-painted pink bouquet around her tilted Polaroid at 60fps.
final class BouquetScreen extends StatefulWidget {
  const BouquetScreen({
    super.key,
    required this.config,
    this.composer = const BouquetComposer(),
    this.startOpened = false,
  });

  final BouquetExperienceConfig config;
  final BouquetComposer composer;
  final bool startOpened;

  @override
  State<BouquetScreen> createState() => _BouquetScreenState();
}

final class _BouquetScreenState extends State<BouquetScreen>
    with TickerProviderStateMixin {
  late final BouquetStageController _controller;

  Size? _cachedViewport;
  EdgeInsets? _cachedSafePadding;
  double? _cachedDpr;
  BouquetComposition? _cachedComposition;
  PaperAndPetalAtlas? _paperAtlas;
  List<LoveNotePlacement> _cachedPlacements = const <LoveNotePlacement>[];
  List<DriftingPetalSpec> _cachedDriftingPetals = const <DriftingPetalSpec>[];
  bool _precachedAssets = false;

  @override
  void initState() {
    super.initState();
    _controller = BouquetStageController(
      vsync: this,
      startOpened: widget.startOpened,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    _controller.updateReducedMotion(reduceMotion);

    // Pre-decode all 5 WebP assets into GPU memory while the sealed envelope is up.
    if (!_precachedAssets) {
      _precachedAssets = true;
      for (final String asset in <String>[
        widget.config.portrait.assetPath,
        BouquetComposer.mainBouquetAsset,
        BouquetComposer.sprayBranchAsset,
        BouquetComposer.clusterLeftAsset,
        BouquetComposer.clusterRightAsset,
      ]) {
        precacheImage(AssetImage(asset), context);
      }
    }
  }

  @override
  void dispose() {
    _paperAtlas?.dispose();
    _controller.dispose();
    super.dispose();
  }

  ({BouquetComposition composition, PaperAndPetalAtlas atlas}) _resolveStage({
    required Size viewport,
    required EdgeInsets safePadding,
    required double dpr,
  }) {
    final double clampedDpr = dpr.clamp(1.0, 2.0);
    if (_cachedComposition != null &&
        _paperAtlas != null &&
        _cachedViewport == viewport &&
        _cachedSafePadding == safePadding &&
        _cachedDpr == clampedDpr) {
      return (composition: _cachedComposition!, atlas: _paperAtlas!);
    }

    final BouquetComposition composition = widget.composer.compose(viewport);
    final ScatterLayoutStrategy strategy =
        ScatterLayoutStrategy.forViewport(viewport);
    final List<LoveNotePlacement> placements = strategy.computePlacements(
      viewport: viewport,
      polaroidSafeZone: composition.polaroidSafeZone,
      messages: widget.config.messages,
      safePadding: safePadding,
    );

    final PaperAndPetalAtlas? previousAtlas = _paperAtlas;
    final PaperAndPetalAtlas nextAtlas = PaperAndPetalAtlas.bake(
      viewport: viewport,
      devicePixelRatio: clampedDpr,
    );
    if (previousAtlas != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        previousAtlas.dispose();
      });
    }

    _cachedViewport = viewport;
    _cachedSafePadding = safePadding;
    _cachedDpr = clampedDpr;
    _cachedComposition = composition;
    _paperAtlas = nextAtlas;
    _cachedPlacements = placements;
    _cachedDriftingPetals = DriftingPetalSpec.generate(
      isPortrait: viewport.aspectRatio < 0.92,
    );

    return (composition: composition, atlas: nextAtlas);
  }

  @override
  Widget build(BuildContext context) {
    final EdgeInsets safePadding = MediaQuery.paddingOf(context);
    final double dpr = MediaQuery.devicePixelRatioOf(context);

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.keyR): _controller.replayBloom,
        const SingleActivator(LogicalKeyboardKey.space): _controller.togglePause,
        const SingleActivator(LogicalKeyboardKey.enter): () {
          if (_controller.envelopeState == EnvelopeState.sealed) {
            final Size s = _cachedViewport ?? MediaQuery.sizeOf(context);
            _controller.openEnvelope(s.center(Offset.zero));
          }
        },
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: BouquetPalette.paperMid,
          body: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final Size viewport = constraints.biggest;
              final ({BouquetComposition composition, PaperAndPetalAtlas atlas})
                  stage = _resolveStage(
                viewport: viewport,
                safePadding: safePadding,
                dpr: dpr,
              );

              return MouseRegion(
                onHover: (PointerHoverEvent event) {
                  _controller.updatePointerParallax(
                    event.localPosition,
                    viewport,
                  );
                },
                onExit: (_) => _controller.resetPointerParallax(),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (TapUpDetails details) {
                    if (!_controller.isEnvelopeVisible) {
                      _controller.spawnPetalBurst(details.localPosition);
                    }
                  },
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      // Layer 0 (0fps static RepaintBoundary): Cold-press watercolor paper.
                      RepaintBoundary(
                        child: CustomPaint(
                          size: viewport,
                          isComplex: true,
                          painter: WatercolorPaperPainter(atlas: stage.atlas),
                        ),
                      ),

                      // Layer 0.5 (Pure GPU quads at 60fps): Drifting & tap watercolor petals
                      // sit behind Aki's Polaroid so petals never drift over her face.
                      IgnorePointer(
                        child: RepaintBoundary(
                          child: AnimatedBuilder(
                            animation: _controller.petalsListenable,
                            builder: (BuildContext context, Widget? _) {
                              return CustomPaint(
                                size: viewport,
                                painter: AmbientPetalsPainter(
                                  atlas: stage.atlas,
                                  petals: _cachedDriftingPetals,
                                  bloomProgress: _controller.bloomProgress,
                                  ambientTime: _controller.ambientTime,
                                  bursts: _controller.bursts,
                                  clockMs: _controller.clockMs,
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                      // Layers 1–4 wrapped in cinematic close-up → wide camera rig.
                      AnimatedBuilder(
                        animation: _controller.stageListenable,
                        builder: (BuildContext context, Widget? _) {
                          final double camScale =
                              _controller.envelopeState == EnvelopeState.sealed
                                  ? 1.0
                                  : MotionChoreography.cameraScale(
                                      bloomProgress: _controller.bloomProgress,
                                      ambientTime: _controller.ambientTime,
                                      reduceMotion: _controller.reduceMotion,
                                    );
                          final Offset drift =
                              _controller.envelopeState == EnvelopeState.sealed
                                  ? Offset.zero
                                  : MotionChoreography.cameraDrift(
                                      bloomProgress: _controller.bloomProgress,
                                      ambientTime: _controller.ambientTime,
                                      reduceMotion: _controller.reduceMotion,
                                    );
                          final Offset parallax = _controller.pointerParallax;

                          return Transform.translate(
                            offset: drift,
                            child: Transform.scale(
                              scale: camScale,
                              alignment: Alignment.center,
                              child: Stack(
                                fit: StackFit.expand,
                                children: <Widget>[
                                  // Layer 1: Asymmetric hand-painted background bouquet & sprays.
                                  for (final WatercolorPlateSpec plate
                                      in stage.composition.backgroundPlates)
                                    WatercolorPlateLayer(
                                      spec: plate,
                                      bloomProgress: _controller.bloomProgress,
                                      ambientTime: _controller.ambientTime,
                                      pointerParallax: parallax,
                                      reduceMotion: _controller.reduceMotion,
                                      devicePixelRatio: dpr,
                                    ),

                                  // Layer 2: Aki's tactile tilted Polaroid print + blush washi tape.
                                  PolaroidPortraitCard(
                                    portrait: widget.config.portrait,
                                    rect: stage.composition.polaroidRect,
                                    tiltRadians:
                                        stage.composition.polaroidTiltRadians,
                                    revealProgress:
                                        _controller.polaroidRevealProgress,
                                    ambientTime: _controller.ambientTime,
                                    pointerParallax: parallax,
                                    reduceMotion: _controller.reduceMotion,
                                    devicePixelRatio: dpr,
                                  ),

                                  // Layer 3: Foreground watercolor rose clusters overlapping
                                  // the bottom-left and top-right Polaroid corners.
                                  for (final WatercolorPlateSpec plate
                                      in stage.composition.foregroundPlates)
                                    WatercolorPlateLayer(
                                      spec: plate,
                                      bloomProgress: _controller.bloomProgress,
                                      ambientTime: _controller.ambientTime,
                                      pointerParallax: parallax,
                                      reduceMotion: _controller.reduceMotion,
                                      devicePixelRatio: dpr,
                                    ),

                                  // Layer 4: Unified handwritten rose-pink notes & ink arrows.
                                  Transform.translate(
                                    offset: Offset(
                                      parallax.dx * 10.0,
                                      parallax.dy * 7.5,
                                    ),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: <Widget>[
                                        for (final LoveNotePlacement placement
                                            in _cachedPlacements)
                                          HandwrittenLoveNote(
                                            placement: placement,
                                            bloomProgress:
                                                _controller.bloomProgress,
                                            ambientTime:
                                                _controller.ambientTime,
                                            reduceMotion:
                                                _controller.reduceMotion,
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                      // Layer 5: Quiet handwritten "bloom again" whisper (bottom-right, no chrome).
                      Positioned(
                        right: safePadding.right + 22,
                        bottom: safePadding.bottom + 18,
                        child: AnimatedBuilder(
                          animation: _controller.bloomListenable,
                          builder: (BuildContext context, Widget? _) {
                            return SubtleReplayNote(
                              opacity: _controller.replayHintOpacity,
                              onReplay: _controller.replayBloom,
                            );
                          },
                        ),
                      ),

                      // Layer 7: 1-tap sealed blush stationery envelope ("for aki").
                      ValueListenableBuilder<EnvelopeState>(
                        valueListenable: _controller.envelopeStateNotifier,
                        builder: (BuildContext context, EnvelopeState state, _) {
                          if (state == EnvelopeState.opened) {
                            return const SizedBox.shrink();
                          }
                          return AnimatedBuilder(
                            animation: _controller.envelopeListenable,
                            builder: (BuildContext context, Widget? _) {
                              return SealedEnvelopeOverlay(
                                recipientText: widget.config.envelopeRecipient,
                                openProgress: _controller.envelopeOpenProgress,
                                onOpen: _controller.openEnvelope,
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

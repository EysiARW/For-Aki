import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../painting/ambient_petals_painter.dart';
import '../theme/bouquet_palette.dart';

/// Lifecycle of the 1-tap sealed stationery envelope opening moment.
enum EnvelopeState {
  sealed,
  opening,
  opened,
}

/// Encapsulates envelope unsealing, bouquet bloom, breeze sway, parallax & taps.
final class BouquetStageController {
  BouquetStageController({
    required TickerProvider vsync,
    bool reduceMotion = false,
    bool startOpened = false,
  })  : _reduceMotion = reduceMotion,
        _envelopeController = AnimationController(
          vsync: vsync,
          duration: BouquetPalette.envelopeOpenDuration,
        ),
        _bloomController = AnimationController(
          vsync: vsync,
          duration: BouquetPalette.totalBloomDuration,
        ),
        _ambientController = AnimationController(
          vsync: vsync,
          duration: BouquetPalette.ambientCycleDuration,
        ),
        envelopeStateNotifier = ValueNotifier<EnvelopeState>(
          startOpened ? EnvelopeState.opened : EnvelopeState.sealed,
        ),
        isPausedNotifier = ValueNotifier<bool>(reduceMotion),
        pointerParallaxNotifier = ValueNotifier<Offset>(Offset.zero),
        _burstVersionNotifier = ValueNotifier<int>(0) {
    stageListenable = Listenable.merge(<Listenable>[
      _bloomController,
      _ambientController,
      pointerParallaxNotifier,
    ]);
    petalsListenable = Listenable.merge(<Listenable>[
      _bloomController,
      _ambientController,
      _burstVersionNotifier,
    ]);

    _envelopeController.addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.completed) {
        envelopeStateNotifier.value = EnvelopeState.opened;
      }
    });

    if (startOpened) {
      _envelopeController.value = 1.0;
      if (_reduceMotion) {
        _bloomController.value = 1.0;
      } else {
        _bloomController.forward();
        _ambientController.repeat();
      }
    }
  }

  static const int _maxBursts = 10;

  final AnimationController _envelopeController;
  final AnimationController _bloomController;
  final AnimationController _ambientController;
  final ValueNotifier<EnvelopeState> envelopeStateNotifier;
  final ValueNotifier<bool> isPausedNotifier;
  final ValueNotifier<Offset> pointerParallaxNotifier;
  final ValueNotifier<int> _burstVersionNotifier;
  final List<PetalBurst> _bursts = <PetalBurst>[];
  final Stopwatch _clock = Stopwatch()..start();

  late final Listenable stageListenable;
  late final Listenable petalsListenable;

  bool _reduceMotion;
  int _burstSeed = 400;

  Listenable get envelopeListenable => _envelopeController;
  Listenable get bloomListenable => _bloomController;

  EnvelopeState get envelopeState => envelopeStateNotifier.value;
  bool get isEnvelopeVisible => envelopeState != EnvelopeState.opened;
  double get envelopeOpenProgress => _envelopeController.value;
  double get bloomProgress => _bloomController.value;
  double get ambientTime => _ambientController.value;
  bool get isPaused => isPausedNotifier.value;
  bool get reduceMotion => _reduceMotion;
  Offset get pointerParallax => pointerParallaxNotifier.value;
  int get clockMs => _clock.elapsedMilliseconds;
  List<PetalBurst> get bursts => List<PetalBurst>.unmodifiable(_bursts);

  /// Normalized reveal progress [0.0..1.0] for Aki's tilted Polaroid print.
  double get polaroidRevealProgress {
    const double start = 0.22;
    const double end = 0.50;
    return ((bloomProgress - start) / (end - start)).clamp(0.0, 1.0);
  }

  /// Gently fades in the bottom-right "bloom again" whisper after bloom finishes.
  double get replayHintOpacity {
    if (isEnvelopeVisible) return 0.0;
    if (_reduceMotion) return 0.78;
    return (((bloomProgress - 0.88) / 0.12).clamp(0.0, 1.0)) * 0.78;
  }

  /// Syncs platform reduced-motion preference cleanly.
  void updateReducedMotion(bool reduceMotion) {
    if (_reduceMotion == reduceMotion) return;
    _reduceMotion = reduceMotion;
    if (_reduceMotion) {
      if (envelopeState != EnvelopeState.sealed) {
        _envelopeController.value = 1.0;
        envelopeStateNotifier.value = EnvelopeState.opened;
        _bloomController.value = 1.0;
      }
      _ambientController.stop();
      pointerParallaxNotifier.value = Offset.zero;
      isPausedNotifier.value = true;
    } else if (!isPaused && envelopeState != EnvelopeState.sealed) {
      _ambientController.repeat();
    }
  }

  /// Unseals the envelope and immediately launches the 60fps watercolor bloom.
  void openEnvelope(Offset sealCenter) {
    if (envelopeState != EnvelopeState.sealed) return;
    spawnPetalBurst(sealCenter, petalCount: 11);

    if (_reduceMotion) {
      _envelopeController.value = 1.0;
      envelopeStateNotifier.value = EnvelopeState.opened;
      _bloomController.value = 1.0;
      return;
    }

    envelopeStateNotifier.value = EnvelopeState.opening;
    isPausedNotifier.value = false;
    _envelopeController.forward(from: 0.0);
    _bloomController.forward(from: 0.0);
    if (!_ambientController.isAnimating) {
      _ambientController.repeat();
    }
  }

  /// Replays the full bouquet bloom from frame 0.
  void replayBloom() {
    _bursts.clear();
    _burstVersionNotifier.value++;
    if (envelopeState == EnvelopeState.sealed) {
      openEnvelope(Offset.zero);
      return;
    }
    if (_reduceMotion) {
      _bloomController.value = 1.0;
      return;
    }
    isPausedNotifier.value = false;
    _bloomController.forward(from: 0.0);
    if (!_ambientController.isAnimating) {
      _ambientController.repeat();
    }
  }

  /// Toggles pause/resume via silent Spacebar shortcut.
  void togglePause() {
    if (envelopeState == EnvelopeState.sealed) {
      openEnvelope(Offset.zero);
      return;
    }
    if (isPaused) {
      isPausedNotifier.value = false;
      if (_bloomController.value < 1.0) {
        _bloomController.forward();
      }
      _ambientController.repeat();
    } else {
      isPausedNotifier.value = true;
      _bloomController.stop();
      _ambientController.stop();
    }
  }

  /// Smoothly updates normalized pointer parallax `[-1..1]` on desktop hover.
  void updatePointerParallax(Offset localPosition, Size viewport) {
    if (_reduceMotion || isPaused || isEnvelopeVisible || viewport.isEmpty) {
      return;
    }
    final double nx = ((localPosition.dx / viewport.width) - 0.5) * 2.0;
    final double ny = ((localPosition.dy / viewport.height) - 0.5) * 2.0;
    final Offset target = Offset(nx.clamp(-1.0, 1.0), ny.clamp(-1.0, 1.0));
    final Offset current = pointerParallaxNotifier.value;
    if ((target - current).distanceSquared < 0.0004) return;
    pointerParallaxNotifier.value = Offset.lerp(current, target, 0.22)!;
  }

  void resetPointerParallax() {
    if (pointerParallaxNotifier.value != Offset.zero) {
      pointerParallaxNotifier.value = Offset.zero;
    }
  }

  /// Spawns a fluttering puff of painted watercolor petals at [origin].
  void spawnPetalBurst(Offset origin, {int petalCount = 7}) {
    final int now = _clock.elapsedMilliseconds;
    _bursts.removeWhere((PetalBurst b) => b.isExpiredAt(now));
    if (_bursts.length >= _maxBursts) {
      _bursts.removeAt(0);
    }
    _bursts.add(
      PetalBurst(
        origin: origin,
        createdAtMs: now,
        durationMs: BouquetPalette.tapBurstDuration.inMilliseconds,
        seed: _burstSeed++,
        petalCount: petalCount,
      ),
    );
    _burstVersionNotifier.value++;
  }

  /// Gently eases subtle sway phase without allocating objects.
  double swayAngle(double amplitude, double phase) {
    if (_reduceMotion) return 0.0;
    return math.sin(ambientTime * math.pi * 2 + phase) * amplitude;
  }

  void dispose() {
    _clock.stop();
    _envelopeController.dispose();
    _bloomController.dispose();
    _ambientController.dispose();
    envelopeStateNotifier.dispose();
    isPausedNotifier.dispose();
    pointerParallaxNotifier.dispose();
    _burstVersionNotifier.dispose();
  }
}

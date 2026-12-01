import 'dart:ui' as ui;

import 'package:aki_pink_bouquet/domain/bouquet_composition.dart';
import 'package:aki_pink_bouquet/domain/bouquet_content.dart';
import 'package:aki_pink_bouquet/layout/scatter_layout_strategy.dart';
import 'package:aki_pink_bouquet/main.dart';
import 'package:aki_pink_bouquet/painting/ambient_petals_painter.dart';
import 'package:aki_pink_bouquet/painting/paper_and_petal_atlas.dart';
import 'package:aki_pink_bouquet/theme/motion_choreography.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BouquetExperienceConfig', () {
    test('contains all twelve requested love messages and kiss emojis verbatim', () {
      final BouquetExperienceConfig config = BouquetExperienceConfig.forAki();
      final List<String> texts =
          config.messages.map((LoveMessage m) => m.text).toList();

      expect(
        texts,
        equals(<String>[
          'i love you so so much my baby',
          'love na love kita aki',
          'super pretty mo baby',
          'mahal na mahal kita, love love ko',
          'miss na miss na kitaaaa',
          'i miss you so so much baby',
          'crush na crush kita',
          'mwuaaa mwuaaaa',
          'mwuaaaa',
          'mwaaa mwaaa',
          '😘',
          '😚',
        ]),
      );
    });

    test('enforces non-empty message invariant', () {
      expect(
        () => LoveMessage(
          text: '   ',
          voice: LoveNoteVoice.marginHandwriting,
          color: Colors.pink,
          revealDelay: 0.5,
          relativeScale: 1.0,
        ),
        throwsArgumentError,
      );
    });
  });

  group('ScatterLayoutStrategy & BouquetComposer', () {
    const BouquetComposer composer = BouquetComposer();
    final BouquetExperienceConfig config = BouquetExperienceConfig.forAki();

    for (final Size viewport in const <Size>[
      Size(375, 812),
      Size(812, 375),
      Size(768, 1024),
      Size(1440, 900),
    ]) {
      test('keeps all scattered notes inside bounds and clear of Polaroid on $viewport', () {
        final BouquetComposition composition = composer.compose(viewport);
        final ScatterLayoutStrategy strategy =
            ScatterLayoutStrategy.forViewport(viewport);
        final List<LoveNotePlacement> placements = strategy.computePlacements(
          viewport: viewport,
          polaroidSafeZone: composition.polaroidSafeZone,
          messages: config.messages,
          safePadding: EdgeInsets.zero,
        );

        expect(composition.backgroundPlates, isNotEmpty);
        expect(composition.foregroundPlates.length, equals(2));
        expect(placements.length, equals(12));

        for (final LoveNotePlacement p in placements) {
          expect(p.center.dx, greaterThan(0));
          expect(p.center.dx, lessThan(viewport.width));
          expect(p.center.dy, greaterThan(0));
          expect(p.center.dy, lessThan(viewport.height));
          expect(
            composition.polaroidRect.contains(p.center),
            isFalse,
            reason: 'Message "${p.message.text}" collided with Polaroid',
          );
        }
      });
    }
  });

  group('MotionChoreography & 60fps GPU petal budget', () {
    test('pulls cinematic camera smoothly from close-up to overscan wide', () {
      final double startScale = MotionChoreography.cameraScale(
        bloomProgress: 0.0,
        ambientTime: 0.0,
        reduceMotion: false,
      );
      final double endScale = MotionChoreography.cameraScale(
        bloomProgress: 1.0,
        ambientTime: 0.0,
        reduceMotion: false,
      );
      final double reducedScale = MotionChoreography.cameraScale(
        bloomProgress: 0.0,
        ambientTime: 0.25,
        reduceMotion: true,
      );

      expect(startScale, closeTo(1.20, 0.001));
      expect(endScale, closeTo(1.02, 0.001));
      expect(reducedScale, equals(1.0));
    });

    test('records 120 GPU-cached petal frames far under 60fps (16.67ms) budget', () {
      const Size viewport = Size(1440, 900);
      final PaperAndPetalAtlas atlas = PaperAndPetalAtlas.bake(
        viewport: viewport,
        devicePixelRatio: 2.0,
      );
      addTearDown(atlas.dispose);

      final List<DriftingPetalSpec> petals =
          DriftingPetalSpec.generate(isPortrait: false);
      final List<PetalBurst> bursts = <PetalBurst>[
        const PetalBurst(
          origin: Offset(720, 450),
          createdAtMs: 0,
          durationMs: 1200,
          seed: 7,
          petalCount: 11,
        ),
      ];

      final Stopwatch sw = Stopwatch()..start();
      for (int frame = 0; frame < 120; frame++) {
        final ui.PictureRecorder rec = ui.PictureRecorder();
        final Canvas canvas = Canvas(rec);
        final AmbientPetalsPainter painter = AmbientPetalsPainter(
          atlas: atlas,
          petals: petals,
          bloomProgress: 1.0,
          ambientTime: frame / 120.0,
          bursts: bursts,
          clockMs: frame * 10,
        );
        painter.paint(canvas, viewport);
        rec.endRecording().dispose();
      }
      sw.stop();

      final double avgMs = sw.elapsedMicroseconds / 1000.0 / 120.0;
      debugPrint(
        'PERF_BENCHMARK: 120 petal+burst frames avg=${avgMs.toStringAsFixed(3)}ms/frame '
        '(total=${sw.elapsedMilliseconds}ms)',
      );
      expect(avgMs, lessThan(4.0));
    });
  });

  group('PinkBouquetApp widget lifecycle', () {
    testWidgets('opens from sealed envelope, blooms Polaroid & all 7 notes cleanly',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final BouquetExperienceConfig config = BouquetExperienceConfig.forAki();
      await tester.pumpWidget(PinkBouquetApp(config: config));
      await tester.pump();

      // Opens initially on the sealed blush stationery envelope.
      expect(find.text('for aki'), findsOneWidget);
      expect(find.text('tap to open'), findsOneWidget);

      // Tap the envelope to unseal & trigger the full bouquet bloom.
      await tester.tap(find.text('for aki'));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump(const Duration(milliseconds: 5200));

      expect(find.text('for aki'), findsNothing);
      expect(find.text('my aki'), findsOneWidget);
      expect(find.text('bloom again'), findsOneWidget);

      for (final LoveMessage message in config.messages) {
        expect(find.text(message.text), findsOneWidget);
      }

      // Tapping anywhere spawns a watercolor petal burst cleanly.
      await tester.tapAt(const Offset(240, 260));
      await tester.pump(const Duration(milliseconds: 200));
    });
  });
}

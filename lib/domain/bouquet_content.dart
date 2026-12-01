import 'package:flutter/material.dart';

import '../theme/bouquet_palette.dart';
import '../theme/motion_choreography.dart';

/// Intentional typographic hierarchy rather than mixed template fonts.
enum LoveNoteVoice {
  /// Larger confident primary handwritten line.
  heroHandwriting,

  /// Intimate everyday handwritten margin scribble.
  marginHandwriting,

  /// Delicate italic serif poetic whisper.
  serifWhisper,

  /// Playful floating kiss emoji accent.
  emojiKiss,
}

/// Optional hand-drawn fountain-pen doodle paired with a love note.
enum NoteDoodleAccent {
  none,
  brushUnderline,
  arrowRightToPortrait,
  arrowUpLeftToPortrait,
}

/// Immutable value object representing a single handwritten love note.
@immutable
final class LoveMessage {
  LoveMessage({
    required String text,
    required this.voice,
    required this.color,
    required this.revealDelay,
    required this.relativeScale,
    this.entranceDirection = NoteEntranceDirection.riseUp,
    this.doodle = NoteDoodleAccent.none,
  })  : text = text.trim(),
        words = text.trim().split(RegExp(r'\s+')) {
    if (this.text.isEmpty) {
      throw ArgumentError.value(text, 'text', 'LoveMessage text must not be empty.');
    }
    if (revealDelay < 0.0 || revealDelay > 1.0) {
      throw RangeError.range(revealDelay, 0, 1, 'revealDelay');
    }
    if (relativeScale <= 0.0) {
      throw ArgumentError.value(
        relativeScale,
        'relativeScale',
        'relativeScale must be positive.',
      );
    }
  }

  final String text;
  final List<String> words;
  final LoveNoteVoice voice;
  final Color color;
  final double revealDelay;
  final double relativeScale;
  final NoteEntranceDirection entranceDirection;
  final NoteDoodleAccent doodle;

  /// Resolves ink typography directly on textured cream paper (no cloudy halos).
  TextStyle resolveStyle(double baseFontSize) {
    final double scaled = baseFontSize * relativeScale;
    switch (voice) {
      case LoveNoteVoice.heroHandwriting:
        return TextStyle(
          fontFamily: BouquetPalette.handwritingFont,
          fontSize: scaled * 1.28,
          fontWeight: FontWeight.w600,
          height: 1.08,
          letterSpacing: 0.2,
          color: color,
        );
      case LoveNoteVoice.marginHandwriting:
        return TextStyle(
          fontFamily: BouquetPalette.handwritingFont,
          fontSize: scaled * 1.10,
          fontWeight: FontWeight.w600,
          height: 1.12,
          letterSpacing: 0.25,
          color: color,
        );
      case LoveNoteVoice.serifWhisper:
        return TextStyle(
          fontFamily: BouquetPalette.serifWhisperFont,
          fontSize: scaled * 1.02,
          fontWeight: FontWeight.w500,
          fontStyle: FontStyle.italic,
          height: 1.16,
          letterSpacing: 0.45,
          color: color,
        );
      case LoveNoteVoice.emojiKiss:
        return TextStyle(
          fontSize: scaled * 1.38,
          height: 1.1,
          fontFamilyFallback: const <String>[
            'Apple Color Emoji',
            'Segoe UI Emoji',
            'Noto Color Emoji',
          ],
        );
    }
  }
}

/// Immutable value object describing Aki's Polaroid portrait print.
@immutable
final class PortraitSpec {
  PortraitSpec({
    required String assetPath,
    required String semanticLabel,
    required String polaroidCaption,
    this.alignment = Alignment.center,
  })  : assetPath = assetPath.trim(),
        semanticLabel = semanticLabel.trim(),
        polaroidCaption = polaroidCaption.trim() {
    if (this.assetPath.isEmpty) {
      throw ArgumentError.value(assetPath, 'assetPath', 'assetPath cannot be empty.');
    }
    if (this.semanticLabel.isEmpty) {
      throw ArgumentError.value(
        semanticLabel,
        'semanticLabel',
        'semanticLabel cannot be empty.',
      );
    }
  }

  final String assetPath;
  final String semanticLabel;
  final String polaroidCaption;
  final Alignment alignment;
}

/// Immutable configuration aggregating her Polaroid and all seven love notes.
@immutable
final class BouquetExperienceConfig {
  BouquetExperienceConfig({
    required this.portrait,
    required List<LoveMessage> messages,
    this.envelopeRecipient = 'for aki',
  }) : messages = List<LoveMessage>.unmodifiable(messages) {
    if (this.messages.isEmpty) {
      throw ArgumentError.value(
        messages,
        'messages',
        'At least one love message is required.',
      );
    }
  }

  /// Handcrafted romantic bouquet & Polaroid letter tailored for Aki.
  factory BouquetExperienceConfig.forAki() {
    return BouquetExperienceConfig(
      envelopeRecipient: 'for aki',
      portrait: PortraitSpec(
        assetPath: 'assets/images/aki_portrait.webp',
        semanticLabel: 'Polaroid portrait of Aki nestled inside a blooming pink watercolor bouquet',
        polaroidCaption: 'my aki',
        alignment: const Alignment(-0.04, 0.22),
      ),
      messages: <LoveMessage>[
        LoveMessage(
          text: 'i love you so so much my baby',
          voice: LoveNoteVoice.heroHandwriting,
          color: BouquetPalette.inkHeroRose,
          revealDelay: 0.40,
          relativeScale: 1.04,
          entranceDirection: NoteEntranceDirection.glideFromLeft,
        ),
        LoveMessage(
          text: 'love na love kita aki',
          voice: LoveNoteVoice.serifWhisper,
          color: BouquetPalette.inkDeepBlush,
          revealDelay: 0.48,
          relativeScale: 1.06,
          entranceDirection: NoteEntranceDirection.riseUp,
          doodle: NoteDoodleAccent.brushUnderline,
        ),
        LoveMessage(
          text: 'super pretty mo baby',
          voice: LoveNoteVoice.marginHandwriting,
          color: BouquetPalette.inkSoftPink,
          revealDelay: 0.56,
          relativeScale: 0.98,
          entranceDirection: NoteEntranceDirection.glideFromLeft,
          doodle: NoteDoodleAccent.arrowRightToPortrait,
        ),
        LoveMessage(
          text: 'mahal na mahal kita, love love ko',
          voice: LoveNoteVoice.heroHandwriting,
          color: BouquetPalette.inkHeroRose,
          revealDelay: 0.64,
          relativeScale: 1.00,
          entranceDirection: NoteEntranceDirection.glideFromRight,
        ),
        LoveMessage(
          text: 'miss na miss na kitaaaa',
          voice: LoveNoteVoice.marginHandwriting,
          color: BouquetPalette.inkWhisperPink,
          revealDelay: 0.72,
          relativeScale: 0.96,
          entranceDirection: NoteEntranceDirection.riseUp,
        ),
        LoveMessage(
          text: 'i miss you so so much baby',
          voice: LoveNoteVoice.serifWhisper,
          color: BouquetPalette.inkSoftPink,
          revealDelay: 0.79,
          relativeScale: 0.98,
          entranceDirection: NoteEntranceDirection.bloomIn,
        ),
        LoveMessage(
          text: 'crush na crush kita',
          voice: LoveNoteVoice.marginHandwriting,
          color: BouquetPalette.inkDeepBlush,
          revealDelay: 0.80,
          relativeScale: 1.02,
          entranceDirection: NoteEntranceDirection.glideFromRight,
          doodle: NoteDoodleAccent.arrowUpLeftToPortrait,
        ),
        LoveMessage(
          text: 'mwuaaa mwuaaaa',
          voice: LoveNoteVoice.marginHandwriting,
          color: BouquetPalette.inkSoftPink,
          revealDelay: 0.62,
          relativeScale: 0.94,
          entranceDirection: NoteEntranceDirection.bloomIn,
        ),
        LoveMessage(
          text: 'mwuaaaa',
          voice: LoveNoteVoice.marginHandwriting,
          color: BouquetPalette.inkWhisperPink,
          revealDelay: 0.68,
          relativeScale: 0.92,
          entranceDirection: NoteEntranceDirection.riseUp,
        ),
        LoveMessage(
          text: 'mwaaa mwaaa',
          voice: LoveNoteVoice.marginHandwriting,
          color: BouquetPalette.inkHeroRose,
          revealDelay: 0.84,
          relativeScale: 0.96,
          entranceDirection: NoteEntranceDirection.glideFromRight,
        ),
        LoveMessage(
          text: '😘',
          voice: LoveNoteVoice.emojiKiss,
          color: BouquetPalette.inkHeroRose,
          revealDelay: 0.52,
          relativeScale: 1.00,
          entranceDirection: NoteEntranceDirection.bloomIn,
        ),
        LoveMessage(
          text: '😚',
          voice: LoveNoteVoice.emojiKiss,
          color: BouquetPalette.inkHeroRose,
          revealDelay: 0.74,
          relativeScale: 1.00,
          entranceDirection: NoteEntranceDirection.bloomIn,
        ),
      ],
    );
  }

  final PortraitSpec portrait;
  final List<LoveMessage> messages;
  final String envelopeRecipient;
}

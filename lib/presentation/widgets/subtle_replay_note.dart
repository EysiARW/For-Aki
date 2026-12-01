import 'package:flutter/material.dart';

import '../../painting/doodle_ink_painter.dart';
import '../../theme/bouquet_palette.dart';

/// Quiet handwritten "bloom again" ink link tucked unobtrusively at bottom-right.
///
/// Replaces SaaS video-player chrome while keeping an accessible >=44x44 tap target.
final class SubtleReplayNote extends StatefulWidget {
  const SubtleReplayNote({
    super.key,
    required this.opacity,
    required this.onReplay,
  });

  final double opacity;
  final VoidCallback onReplay;

  @override
  State<SubtleReplayNote> createState() => _SubtleReplayNoteState();
}

final class _SubtleReplayNoteState extends State<SubtleReplayNote> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    if (widget.opacity <= 0.01) return const SizedBox.shrink();

    return Semantics(
      button: true,
      label: 'Replay blooming pink bouquet animation',
      child: Opacity(
        opacity: _pressed
            ? (widget.opacity * 0.65).clamp(0.0, 1.0)
            : (_hovered ? 1.0 : widget.opacity),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() {
            _hovered = false;
            _pressed = false;
          }),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => setState(() => _pressed = true),
            onTapCancel: () => setState(() => _pressed = false),
            onTapUp: (_) {
              setState(() => _pressed = false);
              widget.onReplay();
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 48, minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    const Text(
                      'bloom again',
                      style: TextStyle(
                        fontFamily: BouquetPalette.handwritingFont,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: BouquetPalette.inkReplayMuted,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 1),
                    SizedBox(
                      width: 78,
                      height: 4,
                      child: CustomPaint(
                        painter: SketchyUnderlinePainter(
                          progress: _hovered ? 1.0 : 0.45,
                          color: BouquetPalette.inkReplayMuted,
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
    );
  }
}

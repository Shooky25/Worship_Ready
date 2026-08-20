import 'package:flutter/material.dart';

class ChordFingering {
  final String chordName;
  final List<int?> frets;
  final List<int>? barres;
  final int? capo;
  final int fretOffset;

  const ChordFingering({
    required this.chordName,
    required this.frets,
    this.barres,
    this.capo,
    this.fretOffset = 1,
  });

  bool get isValid => frets.length == 6 && frets.any((f) => f != null && f >= 0);

  static final Map<String, List<int?>> _commonChords = {
    'C':  [-1, 3, 2, 0, 1, 0],
    'Cm': [-1, 3, 1, 1, 1, -1],
    'C7': [-1, 3, 2, 3, 1, 0],
    'Cmaj7': [-1, 3, 2, 0, 0, 0],
    'D':  [-1, -1, 0, 2, 3, 2],
    'Dm': [-1, -1, 0, 2, 3, 1],
    'D7': [-1, -1, 0, 2, 1, 2],
    'Dm7': [-1, -1, 0, 2, 1, 1],
    'E':  [0, 2, 2, 1, 0, 0],
    'Em': [0, 2, 2, 0, 0, 0],
    'E7': [0, 2, 0, 1, 0, 0],
    'F':  [1, 1, 2, 3, 3, 1],
    'Fm': [1, 1, 1, 3, 3, 1],
    'F7': [1, 1, 2, 1, 3, 1],
    'G':  [3, 2, 0, 0, 0, 3],
    'Gm': [3, 1, 3, 0, 3, 3],
    'G7': [3, 2, 0, 0, 0, 1],
    'A':  [-1, 0, 2, 2, 2, 0],
    'Am': [-1, 0, 2, 2, 1, 0],
    'A7': [-1, 0, 2, 0, 2, 0],
    'B':  [-1, 2, 4, 4, 4, 2],
    'Bm': [-1, 2, 4, 4, 3, 2],
    'B7': [-1, 2, 1, 2, 0, 2],
    'Bb': [-1, 1, 3, 3, 3, 1],
    'Bbm': [-1, 1, 3, 3, 2, 1],
  };

  static ChordFingering forChord(String chordName) {
    final normalized = chordName.trim();
    final frets = _commonChords[normalized];
    if (frets != null) {
      return ChordFingering(chordName: normalized, frets: frets);
    }
    return ChordFingering(chordName: normalized, frets: [-1, -1, 0, 2, 3, 2]);
  }
}

class ChordDiagramPainter extends CustomPainter {
  final ChordFingering fingering;
  final Color stringColor;
  final Color fretColor;
  final Color noteColor;
  final Color rootNoteColor;
  final Color mutedColor;

  ChordDiagramPainter({
    required this.fingering,
    this.stringColor = Colors.grey,
    this.fretColor = Colors.grey,
    this.noteColor = Colors.blue,
    this.rootNoteColor = Colors.blue,
    this.mutedColor = Colors.red,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (!fingering.isValid) return;

    final hPad = size.width * 0.15;
    final vPad = size.height * 0.08;
    final stringCount = fingering.frets.length;
    final fretCount = _fretCount();
    final stringSpacing = (size.width - 2 * hPad) / (stringCount - 1);
    final fretSpacing = (size.height - 2 * vPad - stringSpacing) / fretCount;
    final dotRadius = stringSpacing * 0.35;

    final startX = hPad;
    final startY = vPad + stringSpacing;

    final stringPaint = Paint()
      ..color = stringColor
      ..strokeWidth = 1.0;
    final fretPaint = Paint()
      ..color = fretColor
      ..strokeWidth = 1.0;

    final nutOffset = fingering.capo != null ? fingering.capo! : fingering.fretOffset;

    for (var s = 0; s < stringCount; s++) {
      final x = startX + s * stringSpacing;
      canvas.drawLine(
        Offset(x, startY),
        Offset(x, startY + fretCount * fretSpacing),
        stringPaint,
      );
    }

    for (var f = 0; f <= fretCount; f++) {
      final y = startY + f * fretSpacing;
      canvas.drawLine(
        Offset(startX, y),
        Offset(startX + (stringCount - 1) * stringSpacing, y),
        f == 0
            ? (fretPaint..strokeWidth = 3.0)
            : (fretPaint..strokeWidth = 1.0),
      );
    }

    if (nutOffset > 1) {
      final tp = TextPainter(
        text: TextSpan(
          text: '${nutOffset}fr',
          style: TextStyle(color: fretColor, fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(startX - hPad * 0.5, startY - tp.height * 0.5));
    }

    for (var s = 0; s < stringCount; s++) {
      final fret = fingering.frets[s];
      if (fret == null || fret < 0) {
        final x = startX + s * stringSpacing;
        canvas.drawLine(
          Offset(x - stringSpacing * 0.25, startY - stringSpacing * 0.6),
          Offset(x + stringSpacing * 0.25, startY - stringSpacing * 0.2),
          Paint()
            ..color = mutedColor
            ..strokeWidth = 2.0,
        );
        continue;
      }
      if (fret == 0) continue;

      final x = startX + s * stringSpacing;
      final y = startY + (fret - nutOffset) * fretSpacing + fretSpacing * 0.5;

      final isRoot = s == 0;
      canvas.drawCircle(Offset(x, y), dotRadius, Paint()..color = isRoot ? rootNoteColor : noteColor);
    }

    if (fingering.barres != null) {
      for (final barre in fingering.barres!) {
        final fret = barre;
        final y = startY + (fret - nutOffset) * fretSpacing + fretSpacing * 0.5;
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTRB(
              startX - stringSpacing * 0.2,
              y - dotRadius,
              startX + (stringCount - 1) * stringSpacing + stringSpacing * 0.2,
              y + dotRadius,
            ),
            topLeft: const Radius.circular(4),
            topRight: const Radius.circular(4),
            bottomLeft: const Radius.circular(4),
            bottomRight: const Radius.circular(4),
          ),
          Paint()
            ..color = rootNoteColor.withValues(alpha: 0.4)
            ..style = PaintingStyle.fill,
        );
      }
    }
  }

  int _visibleFretCount() {
    final maxFret = fingering.frets
        .where((f) => f != null && f > 0)
        .fold(0, (max, f) => f! > max ? f! : max);
    return maxFret - (fingering.capo ?? fingering.fretOffset) + 1;
  }

  int _fretCount() {
    final count = _visibleFretCount();
    return count < 4 ? 4 : count.clamp(4, 6);
  }

  @override
  bool shouldRepaint(covariant ChordDiagramPainter oldDelegate) =>
      oldDelegate.fingering != fingering;
}

class ChordDiagramWidget extends StatelessWidget {
  final ChordFingering fingering;
  final double size;

  const ChordDiagramWidget({
    super.key,
    required this.fingering,
    this.size = 80,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          fingering.chordName,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: ChordDiagramPainter(fingering: fingering),
          ),
        ),
      ],
    );
  }
}

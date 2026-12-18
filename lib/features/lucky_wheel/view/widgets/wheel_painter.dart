import 'dart:math';

import 'package:flutter/material.dart';

import '../../model/wheel_prize_model.dart';

/// Fallback hues handed out when two prizes were configured with the same
/// colour, so every slice of the wheel stays visually distinct.
const _fallbackPalette = <Color>[
  Color(0xFF6366F1),
  Color(0xFFEF4444),
  Color(0xFF10B981),
  Color(0xFFF59E0B),
  Color(0xFF3B82F6),
  Color(0xFFEC4899),
  Color(0xFF14B8A6),
  Color(0xFF8B5CF6),
  Color(0xFFF97316),
  Color(0xFF84CC16),
  Color(0xFF06B6D4),
  Color(0xFFA855F7),
];

/// One colour per prize. The configured colour wins unless an earlier prize
/// already uses it — then the next unused palette colour is taken instead.
List<Color> resolveWheelColors(List<WheelPrizeModel> prizes) {
  final used = <int>{};
  final resolved = <Color>[];
  for (final prize in prizes) {
    var color = prize.color;
    if (used.contains(color.toARGB32())) {
      color = _fallbackPalette.firstWhere(
        (c) => !used.contains(c.toARGB32()),
        orElse: () => prize.color,
      );
    }
    used.add(color.toARGB32());
    resolved.add(color);
  }
  return resolved;
}

class WheelPainter extends CustomPainter {
  final List<WheelPrizeModel> prizes;

  const WheelPainter({required this.prizes});

  @override
  void paint(Canvas canvas, Size size) {
    if (prizes.isEmpty) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 6;
    final n = prizes.length;
    final sliceAngle = 2 * pi / n;
    const startOffset = -pi / 2;

    final colors = resolveWheelColors(prizes);
    final segPaint = Paint()..style = PaintingStyle.fill;
    final divPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < n; i++) {
      segPaint.color = colors[i];
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startOffset + i * sliceAngle,
        sliceAngle,
        true,
        segPaint,
      );
    }

    for (int i = 0; i < n; i++) {
      final angle = startOffset + i * sliceAngle;
      canvas.drawLine(
        center,
        Offset(
          center.dx + radius * cos(angle),
          center.dy + radius * sin(angle),
        ),
        divPaint,
      );
    }

    canvas.drawCircle(
      center,
      radius + 1,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    for (int i = 0; i < n; i++) {
      final midAngle = startOffset + (i + 0.5) * sliceAngle;
      final textR = radius * 0.58;
      final prize = prizes[i];
      final icon = prize.showIcon ? prize.emoji.trim() : '';
      final label = prize.label.trim();
      final text = [
        if (icon.isNotEmpty) icon,
        if (label.isNotEmpty) label,
      ].join('\n');
      if (text.isEmpty) continue;

      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: _textColorFor(colors[i]),
            fontSize: icon.isNotEmpty ? 12 : 13,
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
        ),
        textAlign: TextAlign.center,
        maxLines: icon.isNotEmpty ? 3 : 2,
        ellipsis: '...',
        textDirection: _textDirectionFor(label),
      )..layout(maxWidth: radius * (n <= 4 ? 0.46 : 0.36));

      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(midAngle + pi / 2);
      tp.paint(canvas, Offset(-tp.width / 2, -textR - tp.height / 2));
      canvas.restore();
    }

    canvas.drawCircle(center, 24, Paint()..color = Colors.white);
    canvas.drawCircle(
      center,
      24,
      Paint()
        ..color = Colors.grey.shade200
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawCircle(center, 10, Paint()..color = Colors.grey.shade300);
  }

  @override
  bool shouldRepaint(WheelPainter oldDelegate) =>
      oldDelegate.prizes != prizes;

  Color _textColorFor(Color background) {
    return background.computeLuminance() > 0.45
        ? Colors.black.withValues(alpha: 0.82)
        : Colors.white;
  }

  TextDirection _textDirectionFor(String text) {
    final hasRtl = RegExp(r'[\u0600-\u06FF]').hasMatch(text);
    return hasRtl ? TextDirection.rtl : TextDirection.ltr;
  }
}

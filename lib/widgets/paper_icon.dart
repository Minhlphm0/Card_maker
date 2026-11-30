import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum PaperKind { templates, blank, text, sticker, photo, palette, envelope }

class PaperIcon extends StatelessWidget {
  const PaperIcon(this.kind, {super.key, this.size = 32});
  final PaperKind kind;
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _PaperPainter(kind)),
  );
}

class _PaperPainter extends CustomPainter {
  const _PaperPainter(this.kind);
  final PaperKind kind;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48, size.height / 48);
    final edge = Paint()
      ..color = AppTheme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    void sheet(Rect r, Color c) {
      canvas.drawRect(
        r.shift(const Offset(1, 2)),
        Paint()..color = const Color(0x22372825),
      );
      canvas.drawRect(r, Paint()..color = c);
      canvas.drawRect(r, edge);
    }

    if (kind == PaperKind.templates || kind == PaperKind.palette) {
      sheet(const Rect.fromLTWH(4, 4, 28, 34), const Color(0xFF92ADA4));
    }
    if (kind == PaperKind.palette) {
      sheet(const Rect.fromLTWH(9, 8, 28, 34), const Color(0xFFE7B76D));
    }
    sheet(const Rect.fromLTWH(14, 12, 28, 32), const Color(0xFFFFFCF4));
    if (kind == PaperKind.blank || kind == PaperKind.sticker) {
      final fold = Path()
        ..moveTo(30, 12)
        ..lineTo(42, 24)
        ..lineTo(30, 24)
        ..close();
      canvas.drawPath(fold, Paint()..color = const Color(0xFFE7B76D));
      canvas.drawPath(fold, edge);
    }
    if (kind == PaperKind.text) {
      final t = TextPainter(
        text: const TextSpan(
          text: 'Aa',
          style: TextStyle(
            color: AppTheme.ink,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      t.paint(canvas, const Offset(16, 19));
    }
    if (kind == PaperKind.photo) {
      canvas.drawRect(
        const Rect.fromLTWH(17, 16, 22, 21),
        Paint()..color = const Color(0xFF92ADA4),
      );
      canvas.drawCircle(
        const Offset(33, 21),
        3,
        Paint()..color = const Color(0xFFFFE4A9),
      );
      canvas.drawPath(
        Path()
          ..moveTo(17, 37)
          ..lineTo(26, 25)
          ..lineTo(39, 37)
          ..close(),
        Paint()..color = AppTheme.ink,
      );
    }
    if (kind == PaperKind.envelope) {
      sheet(const Rect.fromLTWH(4, 24, 40, 21), const Color(0xFFE7B76D));
      canvas.drawPath(
        Path()
          ..moveTo(4, 24)
          ..lineTo(24, 37)
          ..lineTo(44, 24),
        edge,
      );
    }
    if (kind == PaperKind.sticker) {
      canvas.drawCircle(
        const Offset(25, 33),
        5,
        Paint()..color = AppTheme.plum,
      );
    }
    if (kind == PaperKind.templates) {
      canvas.drawLine(const Offset(20, 23), const Offset(36, 23), edge);
      canvas.drawLine(const Offset(20, 29), const Offset(32, 29), edge);
    }
  }

  @override
  bool shouldRepaint(_PaperPainter oldDelegate) => oldDelegate.kind != kind;
}

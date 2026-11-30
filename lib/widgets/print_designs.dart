import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/card_template.dart';

const prints = {
  'bday_pastel': (
    name: 'Nến mật ong',
    headline: 'Thêm một tuổi',
    style: 'press_cake',
    paper: Color(0xFFFFF0C7),
    ink: Color(0xFFA63232),
    anchor: Offset(0.5, 0.2),
  ),
  'bday_floral': (
    name: 'Vườn cúc',
    headline: 'Tuổi mới rực rỡ',
    style: 'press_flower',
    paper: Color(0xFFF8E6E8),
    ink: Color(0xFF264F47),
    anchor: Offset(0.55, 0.2),
  ),
  'bday_cute': (
    name: 'Rạp xiếc nhỏ',
    headline: 'Mừng sinh nhật',
    style: 'press_tent',
    paper: Color(0xFFFFF1D8),
    ink: Color(0xFF883321),
    anchor: Offset(0.5, 0.77),
  ),
  'love_red': (
    name: 'Thư gấp',
    headline: 'Thương gửi bạn',
    style: 'press_letter',
    paper: Color(0xFFF8DACD),
    ink: Color(0xFF8B303C),
    anchor: Offset(0.5, 0.25),
  ),
  'thanks_minimal': (
    name: 'Nhành ô liu',
    headline: 'Cảm ơn bạn',
    style: 'press_olive',
    paper: Color(0xFFF6F3E6),
    ink: Color(0xFF355746),
    anchor: Offset(0.58, 0.4),
  ),
  'xmas_classic': (
    name: 'Rừng đêm',
    headline: 'Đêm an lành',
    style: 'press_pine',
    paper: Color(0xFF183E4A),
    ink: Color(0xFFFFEFCD),
    anchor: Offset(0.48, 0.25),
  ),
  'congrats_gold': (
    name: 'Bục vinh danh',
    headline: 'Bạn làm được rồi!',
    style: 'press_steps',
    paper: Color(0xFFF8CC68),
    ink: Color(0xFF263751),
    anchor: Offset(0.46, 0.24),
  ),
  'congrats_next': (
    name: 'Chân trời',
    headline: 'Khởi đầu mới',
    style: 'press_sun',
    paper: Color(0xFFDCE7DC),
    ink: Color(0xFF314E60),
    anchor: Offset(0.5, 0.76),
  ),
};
final printsByStyle = {for (final print in prints.values) print.style: print};
void drawPrint(Canvas canvas, Size size, CardTemplate template) {
  final spec = printsByStyle[template.style]!;
  canvas.save();
  canvas.clipRect(Offset.zero & size);
  canvas.scale(size.width / 240, size.height / 300);
  final pen = Paint()..color = spec.ink;
  const rose = Color(0xffcf6654),
      green = Color(0xff52836b),
      gold = Color(0xffe4ab44);
  void rect(double x, double y, double w, double h, Color c) =>
      canvas.drawRect(Rect.fromLTWH(x, y, w, h), pen..color = c);
  void dot(double x, double y, double r, Color c) =>
      canvas.drawCircle(Offset(x, y), r, pen..color = c);
  void triangle(Offset a, Offset b, Offset c, Color color) => canvas.drawPath(
    Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy)
      ..lineTo(c.dx, c.dy)
      ..close(),
    pen..color = color,
  );
  switch (template.style) {
    case 'press_cake':
      rect(36, 212, 166, 36, rose);
      rect(56, 182, 126, 30, spec.ink);
      for (var i = 0; i < 5; i++) {
        final x = 68.0 + i * 24;
        rect(x, 151, 5, 31, green);
        dot(x + 2, 144, 4, gold);
      }
      rect(28, 249, 184, 4, spec.ink);
    case 'press_flower':
      for (var i = 0; i < 3; i++) {
        final x = 40.0 + i * 69, y = i.isEven ? 193.0 : 151.0;
        rect(x - 2, y, 4, 300 - y, green);
        for (var j = 0; j < 8; j++) {
          dot(
            x + 19 * math.cos(j * math.pi / 4),
            y + 19 * math.sin(j * math.pi / 4),
            13,
            Colors.white,
          );
        }
        dot(x, y, 12, gold);
      }
    case 'press_tent':
      for (var i = 0; i < 6; i++) {
        triangle(
          const Offset(120, 36),
          Offset(20.0 + i * 33, 132),
          Offset(53.0 + i * 33, 132),
          i.isEven ? rose : gold,
        );
      }
      rect(36, 132, 168, 42, rose);
      triangle(
        const Offset(120, 129),
        const Offset(94, 174),
        const Offset(146, 174),
        spec.ink,
      );
    case 'press_letter':
      canvas.rotate(-.08);
      rect(24, 166, 178, 91, Colors.white);
      triangle(
        const Offset(24, 166),
        const Offset(113, 224),
        const Offset(202, 166),
        const Color(0xffefb4a4),
      );
      dot(113, 219, 11, spec.ink);
    case 'press_olive':
      canvas.translate(13, 288);
      canvas.rotate(.42);
      rect(0, -142, 2, 142, green);
      for (var i = 1; i < 7; i++) {
        final y = -i * 20.0;
        canvas.drawOval(
          Rect.fromLTWH(i.isEven ? 0 : -25, y, 26, 10),
          pen..color = green,
        );
      }
    case 'press_pine':
      dot(192, 45, 16, gold);
      for (var i = 0; i < 7; i++) {
        final x = i * 43.0;
        final y = i.isEven ? 151.0 : 186.0;
        triangle(
          Offset(x, y),
          Offset(x - 44, 300),
          Offset(x + 45, 300),
          i.isEven ? green : const Color(0xff92b49e),
        );
      }
    case 'press_steps':
      for (var i = 0; i < 4; i++) {
        rect(
          i * 60.0,
          241 - i * 31,
          61,
          65 + i * 31,
          i.isEven ? spec.ink : rose,
        );
      }
      dot(209, 107, 17, rose);
    case 'press_sun':
      dot(169, 88, 40, gold);
      triangle(
        const Offset(-22, 175),
        const Offset(81, 75),
        const Offset(196, 175),
        green,
      );
      triangle(
        const Offset(83, 175),
        const Offset(170, 107),
        const Offset(267, 175),
        spec.ink,
      );
  }
  canvas.restore();
}

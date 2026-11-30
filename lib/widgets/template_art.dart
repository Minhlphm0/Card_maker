import '../widgets/print_designs.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/card_template.dart';

/// A lightweight, original Flutter illustration for each mock card design.
class TemplateArt extends StatelessWidget {
  const TemplateArt({super.key, required this.template, this.compact = false});
  final CardTemplate template;
  final bool compact;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth.isFinite ? box.maxWidth : 300.0;
      final h = box.maxHeight.isFinite ? box.maxHeight : w * 1.25;
      final scale = math.min(w, h) / 220;
      final print = printsByStyle[template.style];
      if (print != null) {
        return AspectRatio(
          aspectRatio: .8,
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: 320,
              height: 400,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(painter: _TemplatePainter(template)),
                  Align(
                    alignment: Alignment(
                      print.anchor.dx * 2 - 1,
                      print.anchor.dy * 2 - 1,
                    ),
                    child: Text(
                      template.headline,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 25,
                        color: print.ink,
                        fontWeight: FontWeight.w700,
                        height: 1.12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      return ClipRRect(
        borderRadius: BorderRadius.circular(compact ? 17 : 24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: _TemplatePainter(template)),
            if (template.style == 'photo') _PhotoWindow(scale: scale, width: w),
            for (var i = 0; i < template.decorations.length; i++)
              _DecorationMark(
                glyph: template.decorations[i],
                index: i,
                scale: scale,
                width: w,
                height: h,
              ),
            Positioned(
              left: 12 * scale,
              top: 12 * scale,
              child: _CategoryLabel(template: template, scale: scale),
            ),
            if (template.style == 'photo')
              Positioned(
                left: 10,
                right: 10,
                bottom: h * .12,
                child: _Headline(
                  template: template,
                  scale: scale,
                  compact: compact,
                  photo: true,
                ),
              )
            else
              Positioned(
                left: 12,
                right: 12,
                top: h * .37,
                child: _Headline(
                  template: template,
                  scale: scale,
                  compact: compact,
                ),
              ),
            if (!compact)
              Positioned(
                right: 14,
                bottom: 12,
                child: _TagLine(tags: template.tags),
              ),
          ],
        ),
      );
    },
  );
}

class TemplateCanvasDecoration extends StatelessWidget {
  const TemplateCanvasDecoration({
    super.key,
    required this.template,
    required this.colors,
  });
  final CardTemplate template;
  final List<Color> colors;
  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _TemplatePainter(template, paintFill: false, palette: colors),
    size: Size.infinite,
  );
}

class _Headline extends StatelessWidget {
  const _Headline({
    required this.template,
    required this.scale,
    required this.compact,
    this.photo = false,
  });
  final CardTemplate template;
  final double scale;
  final bool compact, photo;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (!photo)
        Text(
          template.emoji,
          style: TextStyle(
            fontSize: (compact ? 34 : 48) * scale.clamp(.75, 1.2),
          ),
        ),
      if (!photo) SizedBox(height: 5 * scale),
      Text(
        template.headline.isEmpty ? template.name : template.headline,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: template.style == 'christmas' || template.style == 'graduation'
              ? Colors.white
              : const Color(0xFF352942),
          fontSize: (compact ? 14 : 23) * scale.clamp(.72, 1.15),
          fontWeight: FontWeight.w800,
          height: 1.05,
          letterSpacing: template.style == 'elegant' ? 1.2 : 0,
        ),
      ),
      if (!compact) ...[
        SizedBox(height: 8 * scale),
        Container(
          width: 30 * scale,
          height: 2,
          decoration: BoxDecoration(
            color: template.colors.last.withValues(alpha: .85),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        SizedBox(height: 7 * scale),
        Text(
          template.name,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: const Color(0xFF51475B).withValues(alpha: .75),
            fontSize: 10 * scale,
            letterSpacing: .5,
          ),
        ),
      ],
    ],
  );
}

class _CategoryLabel extends StatelessWidget {
  const _CategoryLabel({required this.template, required this.scale});
  final CardTemplate template;
  final double scale;
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: 9 * scale, vertical: 5 * scale),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .72),
      borderRadius: BorderRadius.circular(30),
      border: Border.all(color: Colors.white.withValues(alpha: .7)),
    ),
    child: Text(
      '${template.emoji}  ${template.category}',
      style: TextStyle(
        color: const Color(0xFF4B4055),
        fontSize: 8.5 * scale,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _TagLine extends StatelessWidget {
  const _TagLine({required this.tags});
  final List<String> tags;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: tags
        .take(2)
        .map(
          (tag) => Container(
            margin: const EdgeInsets.only(left: 4),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .65),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              tag,
              style: const TextStyle(fontSize: 7, color: Color(0xFF544A5E)),
            ),
          ),
        )
        .toList(),
  );
}

class _PhotoWindow extends StatelessWidget {
  const _PhotoWindow({required this.scale, required this.width});
  final double scale, width;
  @override
  Widget build(BuildContext context) => Positioned(
    left: width * .14,
    right: width * .14,
    top: 48 * scale,
    height: 100 * scale,
    child: Container(
      padding: EdgeInsets.all(7 * scale),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFCF5),
        borderRadius: BorderRadius.circular(5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26000000),
            blurRadius: 9,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFFF5C7CE).withValues(alpha: .8),
              const Color(0xFFDBCDF2),
              const Color(0xFFB8D9D0),
            ],
          ),
          borderRadius: BorderRadius.circular(3),
        ),
        child: Center(
          child: Icon(
            Icons.add_a_photo_outlined,
            color: Colors.white.withValues(alpha: .9),
            size: 24 * scale,
          ),
        ),
      ),
    ),
  );
}

class _DecorationMark extends StatelessWidget {
  const _DecorationMark({
    required this.glyph,
    required this.index,
    required this.scale,
    required this.width,
    required this.height,
  });
  final String glyph;
  final int index;
  final double scale, width, height;
  @override
  Widget build(BuildContext context) {
    const spots = [
      Offset(.12, .23),
      Offset(.82, .22),
      Offset(.16, .75),
      Offset(.84, .76),
      Offset(.5, .15),
      Offset(.5, .84),
      Offset(.08, .52),
      Offset(.91, .5),
    ];
    final spot = spots[index % spots.length];
    final size = (index.isEven ? 17.0 : 12.0) * scale.clamp(.72, 1.2);
    return Positioned(
      left: spot.dx * width,
      top: spot.dy * height,
      child: IgnorePointer(
        child: Opacity(
          opacity: index % 3 == 0 ? .88 : .62,
          child: Text(glyph, style: TextStyle(fontSize: size)),
        ),
      ),
    );
  }
}

class _TemplatePainter extends CustomPainter {
  const _TemplatePainter(this.template, {this.paintFill = true, this.palette});
  final CardTemplate template;
  final bool paintFill;
  final List<Color>? palette;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final colors = palette ?? template.colors;
    if (paintFill) {
      canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors.length >= 3 ? colors : [...colors, colors.last],
          ).createShader(rect),
      );
    }
    if (printsByStyle.containsKey(template.style)) {
      drawPrint(canvas, size, template);
      return;
    }
    final w = size.width, h = size.height;
    if (paintFill) {
      final soft = Paint()..color = Colors.white.withValues(alpha: .18);
      canvas.drawCircle(Offset(w * .02, h * .03), w * .25, soft);
      canvas.drawCircle(
        Offset(w * .98, h * .96),
        w * .3,
        Paint()..color = colors.first.withValues(alpha: .32),
      );
    }
    if (template.style == 'elegant' ||
        template.style == 'graduation' ||
        template.style == 'photo') {
      final inset = math.min(w, h) * .055;
      final border = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = template.style == 'elegant' ? 1.5 : 1
        ..color = template.style == 'graduation'
            ? const Color(0xFFE8BD62).withValues(alpha: .8)
            : const Color(0xFFB99857).withValues(alpha: .65);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(inset, inset, w - inset * 2, h - inset * 2),
          Radius.circular(template.style == 'photo' ? 20 : 8),
        ),
        border,
      );
    }
    if (template.style == 'confetti' ||
        template.style == 'cute' ||
        template.style == 'celebration') {
      final colors = [
        const Color(0xFFE66379),
        const Color(0xFF6653B7),
        const Color(0xFFF0A93A),
        const Color(0xFF52A891),
      ];
      for (var i = 0; i < 34; i++) {
        final x = ((i * 47 + 13) % 101) / 100 * w;
        final y = ((i * 31 + 7) % 97) / 100 * h;
        if (y > h * .33 && y < h * .68 && x > w * .15 && x < w * .85) continue;
        final p = Paint()
          ..color = colors[i % colors.length].withValues(alpha: .58);
        if (i.isEven) {
          canvas.drawCircle(Offset(x, y), math.max(1.2, w * .009), p);
        } else {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(x, y),
                width: w * .035,
                height: w * .012,
              ),
              const Radius.circular(4),
            ),
            p,
          );
        }
      }
    }
    if (template.style == 'floral' ||
        template.style == 'botanical' ||
        template.style == 'garden') {
      _leafSprig(canvas, Offset(w * .04, h * .98), w * .28, -1);
      _leafSprig(canvas, Offset(w * .98, h * .06), w * .25, 1);
    }
    if (template.style == 'winter' ||
        template.style == 'stars' ||
        template.style == 'christmas') {
      final p = Paint()
        ..color = Colors.white.withValues(alpha: .7)
        ..strokeWidth = 1;
      for (var i = 0; i < 18; i++) {
        final x = ((i * 43 + 4) % 100) / 100 * w;
        final y = ((i * 29 + 8) % 100) / 100 * h;
        if (x > w * .25 && x < w * .75 && y > h * .35 && y < h * .68) continue;
        canvas.drawCircle(Offset(x, y), i % 3 == 0 ? 2.2 : 1.1, p);
        if (i % 4 == 0) {
          canvas.drawLine(Offset(x - 3, y), Offset(x + 3, y), p);
          canvas.drawLine(Offset(x, y - 3), Offset(x, y + 3), p);
        }
      }
      if (template.style == 'christmas' || template.style == 'winter') {
        _tree(
          canvas,
          Offset(w * .83, h * .77),
          w * .17,
          template.style == 'christmas'
              ? const Color(0xFF0D473A)
              : const Color(0xFF628AA8),
        );
      }
    }
    if (template.style == 'balloons') {
      for (var i = 0; i < 4; i++) {
        final x = w * (.1 + i * .26), y = h * (.12 + (i % 2) * .1);
        final p = Paint()
          ..color = [
            const Color(0xFFEC8FA9),
            const Color(0xFF9981D0),
            const Color(0xFF7CBFC3),
            const Color(0xFFFFC960),
          ][i].withValues(alpha: .7);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x, y),
            width: w * .105,
            height: h * .16,
          ),
          p,
        );
        canvas.drawLine(
          Offset(x, y + h * .08),
          Offset(x + 4, y + h * .2),
          Paint()
            ..color = p.color.withValues(alpha: .65)
            ..strokeWidth = 1,
        );
      }
    }
    if (template.style == 'romantic' ||
        template.style == 'clouds' ||
        template.style == 'letter') {
      final p = Paint()..color = Colors.white.withValues(alpha: .15);
      canvas.drawCircle(Offset(w * .03, h * .58), w * .2, p);
      canvas.drawCircle(Offset(w * .98, h * .32), w * .18, p);
    }
    if (template.style == 'graduation') {
      final cap = Paint()..color = const Color(0xFFE8BD62);
      final path = Path()
        ..moveTo(w * .76, h * .17)
        ..lineTo(w * .9, h * .22)
        ..lineTo(w * .76, h * .27)
        ..lineTo(w * .62, h * .22)
        ..close();
      canvas.drawPath(path, cap);
      canvas.drawRect(Rect.fromLTWH(w * .7, h * .23, w * .12, h * .035), cap);
    }
  }

  void _leafSprig(
    Canvas canvas,
    Offset origin,
    double length,
    double direction,
  ) {
    final stem = Paint()
      ..color = const Color(0xFF64876B).withValues(alpha: .75)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      origin,
      origin + Offset(length * direction, -length * .72),
      stem,
    );
    for (var i = 0; i < 5; i++) {
      final t = (i + 1) / 6;
      final point = origin + Offset(length * direction * t, -length * .72 * t);
      final leaf = Paint()
        ..color = i.isEven
            ? const Color(0xFF8DA982).withValues(alpha: .8)
            : const Color(0xFFB1BF91).withValues(alpha: .82);
      canvas.save();
      canvas.translate(point.dx, point.dy);
      canvas.rotate(direction * (i.isEven ? -.6 : .6));
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: length * .25,
          height: length * .1,
        ),
        leaf,
      );
      canvas.restore();
    }
  }

  void _tree(Canvas canvas, Offset center, double width, Color color) {
    final p = Paint()..color = color.withValues(alpha: .9);
    for (var i = 0; i < 3; i++) {
      final y = center.dy - width * .58 + i * width * .35;
      final path = Path()
        ..moveTo(center.dx, y)
        ..lineTo(center.dx - width * (.34 + i * .12), y + width * .42)
        ..lineTo(center.dx + width * (.34 + i * .12), y + width * .42)
        ..close();
      canvas.drawPath(path, p);
    }
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + width * .53),
        width: width * .14,
        height: width * .22,
      ),
      Paint()..color = const Color(0xFF78543C),
    );
  }

  @override
  bool shouldRepaint(covariant _TemplatePainter oldDelegate) =>
      oldDelegate.template != template ||
      oldDelegate.paintFill != paintFill ||
      oldDelegate.palette != palette;
}

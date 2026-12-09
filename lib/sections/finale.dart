import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../motion.dart';
import '../theme.dart';

const instagramUrl = 'https://www.instagram.com/enerbeat_drumshow/';

/// Блок 6: два тезиса без плашек.
class ExtraSection extends StatelessWidget {
  const ExtraSection({super.key});

  @override
  Widget build(BuildContext context) {
    final r = R(context);
    Widget item(String title, String text, int i) => Reveal(
          delay: Duration(milliseconds: 120 * i),
          child: Column(
            children: [
              Text(title,
                  textAlign: TextAlign.center,
                  style: display(r.fluid(22, 40), height: 1.15, spacing: 0.5)),
              const SizedBox(height: 14),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Text(text,
                    textAlign: TextAlign.center,
                    style: body(r.fluid(16, 19), color: C.muted, weight: 500)),
              ),
            ],
          ),
        );

    return Frame(
      max: 900,
      child: Column(
        children: [
          const Reveal(child: Eyebrow('05', 'ещё о нас', center: true)),
          SizedBox(height: r.wide ? 44 : 30),
          item('КОЛЛАБОРАЦИИ С ТАНЦОРАМИ',
              'создаём совместные постановки, объединяющие барабанный ритм, хореографию и движение', 0),
          Padding(
            padding: EdgeInsets.symmetric(vertical: r.wide ? 44 : 32),
            child: Reveal(child: Container(width: 64, height: 1.5, color: C.gold)),
          ),
          item('ИНДИВИДУАЛЬНЫЕ НОМЕРА',
              'разрабатываем уникальные постановки с учётом концепции, формата и задач мероприятия', 1),
        ],
      ),
    );
  }
}

/// Блок 7: стоимость, ниже Instagram и QR-код.
class FinaleSection extends StatelessWidget {
  const FinaleSection({super.key});

  Future<void> _openInstagram() =>
      launchUrl(Uri.parse(instagramUrl), webOnlyWindowName: '_blank');

  @override
  Widget build(BuildContext context) {
    final r = R(context);
    final bottomGap = ((r.h - (r.wide ? 600 : 500)) * 0.5).clamp(110.0, 230.0);
    return Frame(
      max: 900,
      child: Column(
        children: [
          Reveal(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('ВЫСТУПЛЕНИЕ', style: display(r.fluid(40, 92))),
            ),
          ),
          SizedBox(height: r.wide ? 14 : 8),
          Reveal(
            delay: const Duration(milliseconds: 150),
            child: Text('от 35 000 СОМ',
                style: display(r.fluid(32, 64), color: C.wine)),
          ),
          SizedBox(height: r.wide ? 26 : 18),
          Reveal(
            delay: const Duration(milliseconds: 250),
            child: Container(width: 72, height: 1.5, color: C.gold),
          ),
          SizedBox(height: r.wide ? 44 : 32),
          Reveal(
            child: Pressable(
              onTap: _openInstagram,
              label: 'Instagram',
              child: const CustomPaint(size: Size(54, 54), painter: _InstagramGlyph()),
            ),
          ),
          const SizedBox(height: 18),
          Reveal(
            delay: const Duration(milliseconds: 100),
            child: Pressable(
              onTap: _openInstagram,
              hoverScale: 1.03,
              child: Text('@enerbeat_drumshow',
                  style: body(r.fluid(19, 24), weight: 800, color: C.ink, spacing: 0.3)),
            ),
          ),
          const SizedBox(height: 34),
          Reveal(
            delay: const Duration(milliseconds: 200),
            child: Pressable(
              onTap: _openInstagram,
              hoverScale: 1.03,
              label: 'QR-код Instagram',
              child: CustomPaint(
                painter: const _CornerBrackets(),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: QrImageView(
                    data: instagramUrl,
                    version: QrVersions.auto,
                    size: r.wide ? 210 : 180,
                    padding: const EdgeInsets.all(6),
                    backgroundColor: Colors.white,
                    errorCorrectionLevel: QrErrorCorrectLevel.M,
                    eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: C.wine),
                    dataModuleStyle: const QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square, color: C.ink),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text('наведите или нажмите на QR-код, чтобы открыть профиль',
              style: body(12, color: C.muted, weight: 500, spacing: 1)),
          SizedBox(height: bottomGap),
          Container(height: 1, color: C.line),
          const SizedBox(height: 22),
          Text('ENERBEAT · барабанное шоу · Кыргызстан',
              textAlign: TextAlign.center,
              style: body(12, color: C.muted, weight: 600, spacing: 1.5)),
          const SizedBox(height: 28),
        ],
      ),
    );
  }
}

/// Простой значок Instagram линиями.
class _InstagramGlyph extends CustomPainter {
  const _InstagramGlyph();
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [C.wine, C.wineBright, C.gold],
      ).createShader(Offset.zero & s)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s.width * 0.085;
    final inset = p.strokeWidth / 2;
    final rect = Rect.fromLTWH(inset, inset, s.width - inset * 2, s.height - inset * 2);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(s.width * 0.28)), p);
    canvas.drawCircle(s.center(Offset.zero), s.width * 0.22, p);
    canvas.drawCircle(Offset(s.width * 0.75, s.height * 0.25), s.width * 0.05,
        p..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Золотые уголки вокруг QR-кода.
class _CornerBrackets extends CustomPainter {
  const _CornerBrackets();
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = C.gold
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const l = 26.0;
    for (final c in [
      [Offset.zero, const Offset(1, 1)],
      [Offset(s.width, 0), const Offset(-1, 1)],
      [Offset(0, s.height), const Offset(1, -1)],
      [Offset(s.width, s.height), const Offset(-1, -1)],
    ]) {
      final o = c[0];
      final d = c[1];
      canvas.drawPath(
        Path()
          ..moveTo(o.dx, o.dy + l * d.dy)
          ..lineTo(o.dx, o.dy)
          ..lineTo(o.dx + l * d.dx, o.dy),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

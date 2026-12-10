import 'package:flutter/material.dart';

import '../motion.dart';
import '../photo_viewer.dart';
import '../theme.dart';

/// Блок 1: логотип, подзаголовок, большое фото коллектива с параллаксом.
class HeroSection extends StatefulWidget {
  const HeroSection({super.key});

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection> with SingleTickerProviderStateMixin {
  late final AnimationController _intro =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..forward();

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  Animation<double> _seg(double a, double b, [Curve c = Curves.easeOutCubic]) =>
      CurvedAnimation(parent: _intro, curve: Interval(a, b, curve: c));

  @override
  Widget build(BuildContext context) {
    final r = R(context);
    final sc = ScrollScope.of(context);
    const word = 'ENERBEAT';
    final photoH = r.wide ? (r.w * 0.52).clamp(420.0, r.h * 0.86) : r.w * 1.02;

    return Column(
      children: [
        SizedBox(height: r.wide ? 56 : 34),
        Frame(
          max: 1100,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(word.length, (i) {
                final a = _seg(0.04 * i, 0.04 * i + 0.45, Curves.easeOutQuart);
                return AnimatedBuilder(
                  animation: a,
                  builder: (_, child) => Opacity(
                    opacity: a.value,
                    child: Transform.translate(offset: Offset(0, 60 * (1 - a.value)), child: child),
                  ),
                  child: Text(word[i], style: display(r.wide ? 190 : 120, height: 1.05)),
                );
              }),
            ),
          ),
        ),
        SizedBox(height: r.wide ? 10 : 6),
        Frame(
          max: 1000,
          child: AnimatedBuilder(
            animation: _intro,
            builder: (context, _) {
              final line = _seg(0.35, 0.85).value;
              final text = _seg(0.3, 0.75).value;
              return Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: FractionallySizedBox(
                          widthFactor: line, child: Container(height: 2, color: C.wine)),
                    ),
                  ),
                  SizedBox(width: r.wide ? 22 : 10),
                  Opacity(
                    opacity: text,
                    child: Text.rich(
                      TextSpan(children: [
                        const TextSpan(text: 'БАРАБАННОЕ ШОУ '),
                        TextSpan(text: '№1', style: const TextStyle(color: C.wine)),
                        const TextSpan(text: ' В КЫРГЫЗСТАНЕ'),
                      ]),
                      style: body(r.fluid(10.5, 19), weight: 800, spacing: r.fluid(1.6, 5)),
                    ),
                  ),
                  SizedBox(width: r.wide ? 22 : 10),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                          widthFactor: line, child: Container(height: 2, color: C.wine)),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        SizedBox(height: r.wide ? 44 : 28),
        // Фото на всю ширину: медленно уезжает и растворяется в белом.
        SizedBox(
          height: photoH,
          width: double.infinity,
          child: MouseRegion(
            cursor: SystemMouseCursors.zoomIn,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => openPhotoViewer(
                context,
                photos: const ['assets/img/b1_038.jpg'],
              ),
              child: ClipRect(
                child: AnimatedBuilder(
              animation: Listenable.merge([sc, _intro]),
              builder: (context, _) {
                final off = sc.hasClients ? sc.offset : 0.0;
                final intro = _seg(0.15, 1, Curves.easeOutQuart).value;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Opacity(
                      opacity: intro,
                      child: Transform.translate(
                        offset: Offset(0, off * 0.32),
                        child: Transform.scale(
                          scale: 1.14 - 0.08 * intro + off * 0.00012,
                          child: Image.asset(
                            'assets/img/b1_038.jpg',
                            fit: BoxFit.cover,
                            alignment: const Alignment(0, -0.25),
                          ),
                        ),
                      ),
                    ),
                    // мягкий переход в белый снизу
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0, 0.12, 0.62, 1],
                          colors: [Colors.white, Color(0x00FFFFFF), Color(0x00FFFFFF), Colors.white],
                        ),
                      ),
                    ),
                    // белая вуаль усиливается по мере прокрутки
                    IgnorePointer(
                      child: ColoredBox(
                        color: Colors.white
                            .withValues(alpha: (off / (photoH * 1.1)).clamp(0.0, 0.85)),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    ),
      ],
    );
  }
}

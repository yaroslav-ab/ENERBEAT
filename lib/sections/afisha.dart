import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../motion.dart';
import '../theme.dart';

const _numbers = ['ирландский', 'майкл джексон', 'дабстеп', 'сафридуо', 'гусары', 'этно', 'дюна'];

const costumes = [
  'assets/img/b3_002.jpg',
  'assets/img/b3_102.jpg',
  'assets/img/b3_110.jpg',
  'assets/img/b3_149.jpg',
  'assets/img/b3_187.jpg',
  'assets/img/b3_286.jpg',
];

/// Большое число страниц, чтобы галереи листались по кругу.
const _loop = 10000;

/// Блок 3: «Афиша» с переключателем НОМЕРА / КОСТЮМЫ.
class AfishaSection extends StatefulWidget {
  const AfishaSection({super.key});

  @override
  State<AfishaSection> createState() => _AfishaSectionState();
}

class _AfishaSectionState extends State<AfishaSection> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final r = R(context);
    return Column(
      children: [
        Frame(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Reveal(child: Eyebrow('02', 'афиша')),
              const SizedBox(height: 18),
              Reveal(
                delay: const Duration(milliseconds: 100),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text('АФИША', style: display(r.fluid(48, 96))),
                    const SizedBox(width: 24),
                    Expanded(child: Container(height: 2, color: C.wine)),
                  ],
                ),
              ),
              SizedBox(height: r.wide ? 44 : 28),
              Reveal(
                delay: const Duration(milliseconds: 200),
                child: Center(
                  child: _Toggle(index: _tab, onChanged: (i) => setState(() => _tab = i)),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: r.wide ? 40 : 26),
        Reveal(
          delay: const Duration(milliseconds: 300),
          child: AnimatedSize(
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOutCubic,
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 650),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, a) => FadeTransition(
                opacity: a,
                child: SlideTransition(
                  position: Tween(begin: const Offset(0, 0.06), end: Offset.zero).animate(a),
                  child: child,
                ),
              ),
              child: _tab == 0
                  ? const _NumbersCarousel(key: ValueKey('numbers'))
                  : const _CostumesCarousel(key: ValueKey('costumes')),
            ),
          ),
        ),
      ],
    );
  }
}

class _Toggle extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;
  const _Toggle({required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final r = R(context);
    Widget label(String t, int i) => Expanded(
          child: Semantics(
            button: true,
            selected: index == i,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: Center(
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 380),
                    style: display(r.wide ? 17 : 14,
                        color: index == i ? Colors.white : C.ink, spacing: 1.6),
                    child: Text(t),
                  ),
                ),
              ),
            ),
          ),
        );

    return Container(
      constraints: const BoxConstraints(maxWidth: 560),
      height: r.wide ? 66 : 56,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: C.paper,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: C.line),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            alignment: index == 0 ? Alignment.centerLeft : Alignment.centerRight,
            duration: const Duration(milliseconds: 520),
            curve: Curves.easeOutCubic,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  gradient: const LinearGradient(colors: [C.wine, C.wineBright]),
                  boxShadow: [
                    BoxShadow(
                        color: C.wine.withValues(alpha: 0.3),
                        blurRadius: 18,
                        offset: const Offset(0, 6)),
                  ],
                ),
              ),
            ),
          ),
          Row(children: [label('НОМЕРА', 0), label('КОСТЮМЫ', 1)]),
        ],
      ),
    );
  }
}

/// Названия номеров: крупный текст без плашек, листается свайпом.
class _NumbersCarousel extends StatefulWidget {
  const _NumbersCarousel({super.key});

  @override
  State<_NumbersCarousel> createState() => _NumbersCarouselState();
}

class _NumbersCarouselState extends State<_NumbersCarousel> {
  final _pc = PageController(initialPage: _numbers.length * (_loop ~/ 2 ~/ _numbers.length));
  int _i = 0;

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  void _go(int d) => _pc.animateToPage((_pc.page ?? 0).round() + d,
      duration: const Duration(milliseconds: 700), curve: Curves.easeInOutCubic);

  @override
  Widget build(BuildContext context) {
    final r = R(context);
    final n = _numbers.length;
    return Column(
      children: [
        SizedBox(
          height: r.wide ? 230 : 170,
          child: ScrollConfiguration(
            behavior: const DragEverywhere(),
            child: PageView.builder(
              controller: _pc,
              itemCount: _loop,
              onPageChanged: (p) => setState(() => _i = p % n),
              itemBuilder: (context, p) => AnimatedBuilder(
                animation: _pc,
                builder: (context, _) {
                  final page = _pc.hasClients && _pc.position.haveDimensions
                      ? _pc.page!
                      : _pc.initialPage.toDouble();
                  final d = (p - page).clamp(-1.0, 1.0);
                  final a = d.abs();
                  return Opacity(
                    opacity: (1 - a * 1.3).clamp(0.0, 1.0),
                    child: ImageFiltered(
                      enabled: a > 0.01,
                      imageFilter: ImageFilter.blur(sigmaX: a * 10, sigmaY: a * 10),
                      child: Transform.translate(
                        offset: Offset(d * -r.w * 0.35, 0),
                        child: Transform.scale(
                          scale: 1 - a * 0.12,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: r.gutter),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text((p % n + 1).toString().padLeft(2, '0'),
                                    style: body(13, color: C.gold, weight: 800, spacing: 3)),
                                const SizedBox(height: 10),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(_numbers[p % n],
                                      style: display(r.fluid(52, 124), height: 1.1)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GhostArrow(onTap: () => _go(-1), forward: false),
            const SizedBox(width: 22),
            Dots(count: n, index: _i),
            const SizedBox(width: 22),
            GhostArrow(onTap: () => _go(1), forward: true),
          ],
        ),
        const SizedBox(height: 14),
        Text('листайте влево / вправо', style: body(12, color: C.muted, weight: 500, spacing: 1)),
      ],
    );
  }
}

/// Костюмы: фото листаются свайпом, по нажатию — полноэкранный просмотр.
class _CostumesCarousel extends StatefulWidget {
  const _CostumesCarousel({super.key});

  @override
  State<_CostumesCarousel> createState() => _CostumesCarouselState();
}

class _CostumesCarouselState extends State<_CostumesCarousel> {
  PageController? _pc;
  double _fraction = 0;
  int _i = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final r = R(context);
    final f = r.wide ? 0.34 : 0.72;
    if (f != _fraction) {
      final page = _pc?.hasClients == true
          ? _pc!.page!.round()
          : costumes.length * (_loop ~/ 2 ~/ costumes.length);
      _pc?.dispose();
      _pc = PageController(viewportFraction: f, initialPage: page);
      _fraction = f;
    }
    for (final c in costumes) {
      precacheImage(AssetImage(c), context);
    }
  }

  @override
  void dispose() {
    _pc?.dispose();
    super.dispose();
  }

  void _go(int d) => _pc!.animateToPage((_pc!.page ?? 0).round() + d,
      duration: const Duration(milliseconds: 650), curve: Curves.easeInOutCubic);

  void _open(int page) {
    final current = (_pc!.page ?? page.toDouble()).round();
    if (page != current) {
      _go(page - current);
      return;
    }
    Navigator.of(context).push(PageRouteBuilder(
      opaque: false,
      transitionDuration: const Duration(milliseconds: 520),
      reverseTransitionDuration: const Duration(milliseconds: 420),
      pageBuilder: (_, a, __) => FadeTransition(
        opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
        child: CostumeViewer(
          initialPage: page,
          onPage: (p) {
            if (_pc!.hasClients) _pc!.jumpToPage(p);
          },
        ),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final r = R(context);
    final n = costumes.length;
    final itemW = r.w * _fraction;
    final h = (itemW * 1.42).clamp(320.0, 620.0);
    return Column(
      children: [
        SizedBox(
          height: h,
          child: ScrollConfiguration(
            behavior: const DragEverywhere(),
            child: PageView.builder(
              controller: _pc,
              itemCount: _loop,
              onPageChanged: (p) => setState(() => _i = p % n),
              itemBuilder: (context, p) => AnimatedBuilder(
                animation: _pc!,
                builder: (context, child) {
                  final page = _pc!.hasClients && _pc!.position.haveDimensions
                      ? _pc!.page!
                      : _pc!.initialPage.toDouble();
                  final a = (p - page).abs().clamp(0.0, 1.0);
                  return Opacity(
                    opacity: 1 - a * 0.45,
                    child: Transform.scale(scale: 1 - a * 0.13, child: child),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: MouseRegion(
                    cursor: SystemMouseCursors.zoomIn,
                    child: GestureDetector(
                      onTap: () => _open(p),
                      child: Hero(
                        tag: 'costume_$p',
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.asset(costumes[p % n],
                              fit: BoxFit.cover, alignment: const Alignment(0, -0.3)),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GhostArrow(onTap: () => _go(-1), forward: false),
            const SizedBox(width: 22),
            Dots(count: n, index: _i),
            const SizedBox(width: 22),
            GhostArrow(onTap: () => _go(1), forward: true),
          ],
        ),
        const SizedBox(height: 14),
        Text('нажмите на фото, чтобы рассмотреть',
            style: body(12, color: C.muted, weight: 500, spacing: 1)),
      ],
    );
  }
}

/// Полноэкранный просмотр костюмов: свайпы, крестик, стрелки и Esc на ПК.
class CostumeViewer extends StatefulWidget {
  final int initialPage;
  final ValueChanged<int> onPage;
  const CostumeViewer({super.key, required this.initialPage, required this.onPage});

  @override
  State<CostumeViewer> createState() => _CostumeViewerState();
}

class _CostumeViewerState extends State<CostumeViewer> {
  late final _pc = PageController(initialPage: widget.initialPage);
  late int _page = widget.initialPage;
  final _focus = FocusNode();

  @override
  void dispose() {
    _pc.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _go(int d) => _pc.animateToPage(_page + d,
      duration: const Duration(milliseconds: 500), curve: Curves.easeInOutCubic);

  @override
  Widget build(BuildContext context) {
    final r = R(context);
    final n = costumes.length;
    return KeyboardListener(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: (e) {
        if (e is! KeyDownEvent) return;
        if (e.logicalKey == LogicalKeyboardKey.escape) Navigator.of(context).pop();
        if (e.logicalKey == LogicalKeyboardKey.arrowRight) _go(1);
        if (e.logicalKey == LogicalKeyboardKey.arrowLeft) _go(-1);
      },
      child: Material(
        type: MaterialType.transparency,
        child: Stack(
          children: [
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                child: const ColoredBox(color: Color(0xF0FFFFFF)),
              ),
            ),
            Positioned.fill(
              child: ScrollConfiguration(
                behavior: const DragEverywhere(),
                child: PageView.builder(
                  controller: _pc,
                  itemCount: _loop,
                  onPageChanged: (p) {
                    setState(() => _page = p);
                    widget.onPage(p);
                  },
                  itemBuilder: (context, p) => Padding(
                    padding: EdgeInsets.fromLTRB(
                        r.wide ? 110 : 12, r.wide ? 70 : 76, r.wide ? 110 : 12, r.wide ? 50 : 60),
                    child: Center(
                      child: Hero(
                        tag: 'costume_$p',
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.asset(costumes[p % n], fit: BoxFit.contain),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: r.wide ? 40 : 20,
              top: r.wide ? 30 : 22,
              child: Text(
                '${(_page % n + 1).toString().padLeft(2, '0')} / ${n.toString().padLeft(2, '0')}',
                style: display(r.wide ? 20 : 16, spacing: 1),
              ),
            ),
            Positioned(
              right: r.wide ? 30 : 12,
              top: r.wide ? 20 : 10,
              child: Pressable(
                onTap: () => Navigator.of(context).pop(),
                label: 'Закрыть',
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: C.line),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 16),
                    ],
                  ),
                  child: const Icon(Icons.close_rounded, color: C.ink, size: 24),
                ),
              ),
            ),
            if (r.wide) ...[
              Positioned(
                left: 36,
                top: 0,
                bottom: 0,
                child: Center(child: GhostArrow(onTap: () => _go(-1), forward: false)),
              ),
              Positioned(
                right: 36,
                top: 0,
                bottom: 0,
                child: Center(child: GhostArrow(onTap: () => _go(1), forward: true)),
              ),
            ],
            Positioned(
              left: 0,
              right: 0,
              bottom: r.wide ? 18 : 22,
              child: Center(child: Dots(count: n, index: _page % n)),
            ),
          ],
        ),
      ),
    );
  }
}

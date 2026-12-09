import 'dart:ui';

import 'package:flutter/material.dart';

import 'theme.dart';

/// Передаёт контроллер прокрутки страницы вниз по дереву.
class ScrollScope extends InheritedWidget {
  final ScrollController controller;
  const ScrollScope({super.key, required this.controller, required super.child});

  static ScrollController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ScrollScope>()!.controller;

  @override
  bool updateShouldNotify(ScrollScope old) => old.controller != controller;
}

/// Плавное появление при прокрутке: прозрачность, сдвиг и мягкий blur.
class Reveal extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Offset from;
  final double blur;
  const Reveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.from = const Offset(0, 48),
    this.blur = 12,
  });

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
  late final Animation<double> _t = CurvedAnimation(parent: _c, curve: Curves.easeOutQuart);
  ScrollController? _sc;
  bool _triggered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final sc = ScrollScope.of(context);
    if (sc != _sc) {
      _sc?.removeListener(_check);
      _sc = sc..addListener(_check);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _check() {
    if (_triggered || !mounted) return;
    final ro = context.findRenderObject();
    if (ro is! RenderBox || !ro.attached || !ro.hasSize) return;
    final y = ro.localToGlobal(Offset.zero).dy;
    if (y < MediaQuery.sizeOf(context).height * 0.9) {
      _triggered = true;
      _sc?.removeListener(_check);
      Future.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _sc?.removeListener(_check);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (context, child) {
        final v = _t.value;
        final s = widget.blur * (1 - v);
        return ImageFiltered(
          enabled: v < 1 && widget.blur > 0,
          imageFilter: ImageFilter.blur(sigmaX: s, sigmaY: s),
          child: Opacity(
            opacity: v,
            child: Transform.translate(offset: widget.from * (1 - v), child: child),
          ),
        );
      },
    );
  }
}

/// Кнопка без «кнопочного» вида: курсор-рука и лёгкий отклик на наведение.
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final double hoverScale;
  final String? label;
  const Pressable(
      {super.key, required this.child, required this.onTap, this.hoverScale = 1.06, this.label});

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _hover = false;
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final scale = _down ? 0.94 : (_hover ? widget.hoverScale : 1.0);
    return Semantics(
      button: true,
      label: widget.label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _down = true),
          onTapCancel: () => setState(() => _down = false),
          onTapUp: (_) => setState(() => _down = false),
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: scale,
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutBack,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Бордовая круглая кнопка со стрелкой — листает фото.
class ArrowCircle extends StatelessWidget {
  final VoidCallback onTap;
  final IconData icon;
  final double size;
  const ArrowCircle(
      {super.key, required this.onTap, this.icon = Icons.arrow_forward_rounded, this.size = 58});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      label: 'Следующее фото',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [C.wineBright, C.wine],
          ),
          boxShadow: [
            BoxShadow(
                color: C.wine.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 10)),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: size * 0.42),
      ),
    );
  }
}

/// Тонкая бордовая стрелка вниз без круга, мягко «дышит».
class DownArrow extends StatefulWidget {
  final VoidCallback onTap;
  const DownArrow({super.key, required this.onTap});

  @override
  State<DownArrow> createState() => _DownArrowState();
}

class _DownArrowState extends State<DownArrow> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))
        ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Pressable(
        onTap: widget.onTap,
        hoverScale: 1.12,
        label: 'Дальше',
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, __) => Transform.translate(
              offset: Offset(0, Curves.easeInOut.transform(_c.value) * 10),
              child: const CustomPaint(size: Size(30, 64), painter: _ArrowPainter()),
            ),
          ),
        ),
      ),
    );
  }
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter();
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = C.wine
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final cx = s.width / 2;
    canvas.drawLine(Offset(cx, 0), Offset(cx, s.height - 2), p);
    final path = Path()
      ..moveTo(cx - s.width / 2 + 2, s.height - s.width / 2 - 2)
      ..lineTo(cx, s.height - 2)
      ..lineTo(cx + s.width / 2 - 2, s.height - s.width / 2 - 2);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Точки-индикатор текущего слайда.
class Dots extends StatelessWidget {
  final int count;
  final int index;
  const Dots({super.key, required this.count, required this.index});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (i) {
        final on = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: on ? 26 : 7,
          height: 7,
          decoration: BoxDecoration(
            color: on ? C.wine : C.line,
            borderRadius: BorderRadius.circular(8),
          ),
        );
      }),
    );
  }
}

/// Маленькая круглая кнопка-контур для стрелок «назад / вперёд».
class GhostArrow extends StatelessWidget {
  final VoidCallback onTap;
  final bool forward;
  const GhostArrow({super.key, required this.onTap, required this.forward});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      label: forward ? 'Вперёд' : 'Назад',
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: C.line, width: 1.2),
          color: Colors.white,
        ),
        child: Icon(forward ? Icons.east_rounded : Icons.west_rounded, color: C.wine, size: 20),
      ),
    );
  }
}

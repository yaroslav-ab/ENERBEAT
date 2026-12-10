import 'package:flutter/material.dart';

import '../motion.dart';
import '../photo_viewer.dart';
import '../theme.dart';

/// Блоки 4 и 5: крупный заголовок, описание, справа фото с бордовой стрелкой.
class StorySection extends StatelessWidget {
  final String title;
  final String text;
  final List<String> photos;
  const StorySection({
    super.key,
    required this.title,
    required this.text,
    required this.photos,
  });

  @override
  Widget build(BuildContext context) {
    final r = R(context);

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Reveal(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: display(r.fluid(56, 112))),
              const SizedBox(width: 18),
              Container(width: r.wide ? 56 : 34, height: 3, color: C.wine),
            ],
          ),
        ),
        SizedBox(height: r.wide ? 26 : 16),
        Reveal(
          delay: const Duration(milliseconds: 220),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Text(text, style: caption(r.fluid(16, 19))),
          ),
        ),
      ],
    );

    final gallery = Reveal(
      delay: const Duration(milliseconds: 150),
      from: const Offset(70, 20),
      blur: 18,
      child: PhotoStepper(photos: photos),
    );

    return Frame(
      child: r.wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 5, child: copy),
                const SizedBox(width: 56),
                Expanded(flex: 7, child: gallery),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                copy,
                const SizedBox(height: 30),
                Padding(padding: const EdgeInsets.only(left: 28), child: gallery),
              ],
            ),
    );
  }
}

/// Фото с переключением по стрелке (и свайпом).
class PhotoStepper extends StatefulWidget {
  final List<String> photos;
  const PhotoStepper({super.key, required this.photos});

  @override
  State<PhotoStepper> createState() => _PhotoStepperState();
}

class _PhotoStepperState extends State<PhotoStepper> {
  int _i = 0;
  int _dir = 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final p in widget.photos) {
      precacheImage(AssetImage(p), context);
    }
  }

  void _step(int d) => setState(() {
        _dir = d;
        _i = (_i + d) % widget.photos.length;
      });

  @override
  Widget build(BuildContext context) {
    final r = R(context);
    final n = widget.photos.length;
    const radius = BorderRadius.only(
      topLeft: Radius.circular(110),
      topRight: Radius.circular(16),
      bottomLeft: Radius.circular(16),
      bottomRight: Radius.circular(16),
    );

    return GestureDetector(
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v < -150) _step(1);
        if (v > 150) _step(-1);
      },
      child: AspectRatio(
        aspectRatio: r.wide ? 1.0 : 0.82,
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: MouseRegion(
                  cursor: SystemMouseCursors.zoomIn,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => openPhotoViewer(
                      context,
                      photos: widget.photos,
                      initialIndex: _i,
                      onIndexChanged: (idx) {
                        if (mounted && idx != _i) {
                          setState(() => _i = idx);
                        }
                      },
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 900),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      layoutBuilder: (current, previous) =>
                          Stack(fit: StackFit.expand, children: [...previous, if (current != null) current]),
                      transitionBuilder: (child, a) {
                        final incoming = child.key == ValueKey(_i);
                        return FadeTransition(
                          opacity: a,
                          child: SlideTransition(
                            position: Tween(
                              begin: Offset((incoming ? 0.08 : -0.08) * _dir, 0),
                              end: Offset.zero,
                            ).animate(a),
                            child: ScaleTransition(
                              scale: Tween(begin: 1.08, end: 1.0).animate(a),
                              child: child,
                            ),
                          ),
                        );
                      },
                      child: Image.asset(
                        widget.photos[_i],
                        key: ValueKey(_i),
                        fit: BoxFit.cover,
                        alignment: const Alignment(0, -0.35),
                      ),
                    ),
                  ),
                ),
              ),
              // лёгкое затемнение снизу для счётчика
              const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.6, 1],
                      colors: [Color(0x00000000), Color(0x66000000)],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 22,
                bottom: 24,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child: Text(
                    '${_i + 1} / $n',
                    key: ValueKey(_i),
                    style: body(14, color: Colors.white, weight: 700, spacing: 2),
                  ),
                ),
              ),
              Positioned(
                right: 18,
                bottom: 18,
                child: ArrowCircle(onTap: () => _step(1), size: r.wide ? 64 : 54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

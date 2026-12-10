import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'motion.dart';
import 'theme.dart';

const _loop = 10000;

/// Открывает полноэкранный просмотр одной фотографии или галереи.
Future<void> openPhotoViewer(
  BuildContext context, {
  required List<String> photos,
  int initialIndex = 0,
  int? initialPage,
  ValueChanged<int>? onPage,
  ValueChanged<int>? onIndexChanged,
  String Function(int page)? heroTagBuilder,
}) {
  final n = photos.length;
  final startPage = n <= 1
      ? 0
      : (initialPage ?? n * (_loop ~/ 2 ~/ n) + (initialIndex % n));

  return Navigator.of(context).push(PageRouteBuilder(
    opaque: false,
    transitionDuration: const Duration(milliseconds: 520),
    reverseTransitionDuration: const Duration(milliseconds: 420),
    pageBuilder: (_, a, __) {
      final curved = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
      Widget viewer = PhotoViewer(
        photos: photos,
        initialPage: startPage,
        onPage: onPage,
        onIndexChanged: onIndexChanged,
        heroTagBuilder: heroTagBuilder,
      );
      if (heroTagBuilder == null) {
        viewer = ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
          child: viewer,
        );
      }
      return FadeTransition(opacity: curved, child: viewer);
    },
  ));
}

/// Полноэкранный просмотр фотографий: свайпы, крестик, стрелки и Esc на ПК.
class PhotoViewer extends StatefulWidget {
  final List<String> photos;
  final int initialPage;
  final ValueChanged<int>? onPage;
  final ValueChanged<int>? onIndexChanged;
  final String Function(int page)? heroTagBuilder;

  const PhotoViewer({
    super.key,
    required this.photos,
    this.initialPage = 0,
    this.onPage,
    this.onIndexChanged,
    this.heroTagBuilder,
  });

  @override
  State<PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<PhotoViewer> {
  late final PageController _pc = PageController(initialPage: widget.initialPage);
  late int _page = widget.initialPage;
  final _focus = FocusNode();

  @override
  void dispose() {
    _pc.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _go(int d) {
    if (widget.photos.length <= 1) return;
    _pc.animateToPage(_page + d,
        duration: const Duration(milliseconds: 500), curve: Curves.easeInOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final r = R(context);
    final n = widget.photos.length;
    final multi = n > 1;

    return KeyboardListener(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: (e) {
        if (e is! KeyDownEvent) return;
        if (e.logicalKey == LogicalKeyboardKey.escape) Navigator.of(context).pop();
        if (multi && e.logicalKey == LogicalKeyboardKey.arrowRight) _go(1);
        if (multi && e.logicalKey == LogicalKeyboardKey.arrowLeft) _go(-1);
      },
      child: Material(
        type: MaterialType.transparency,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(context).pop(),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                  child: const ColoredBox(color: Color(0xF0FFFFFF)),
                ),
              ),
            ),
            Positioned.fill(
              child: ScrollConfiguration(
                behavior: const DragEverywhere(),
                child: PageView.builder(
                  controller: _pc,
                  physics: multi ? null : const NeverScrollableScrollPhysics(),
                  itemCount: multi ? _loop : 1,
                  onPageChanged: (p) {
                    setState(() => _page = p);
                    widget.onPage?.call(p);
                    widget.onIndexChanged?.call(p % n);
                  },
                  itemBuilder: (context, p) {
                    Widget img = ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(widget.photos[p % n], fit: BoxFit.contain),
                    );
                    if (widget.heroTagBuilder != null) {
                      img = Hero(tag: widget.heroTagBuilder!(p), child: img);
                    }
                    return GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: () => Navigator.of(context).pop(),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                            r.wide ? 110 : 12, r.wide ? 70 : 76, r.wide ? 110 : 12, r.wide ? 50 : 60),
                        child: Center(
                          child: GestureDetector(
                            onTap: () {},
                            child: img,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            if (multi)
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
            if (multi && r.wide) ...[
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
            if (multi)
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

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'motion.dart';
import 'sections/about.dart';
import 'sections/afisha.dart';
import 'sections/finale.dart';
import 'sections/hero.dart';
import 'sections/story.dart';
import 'theme.dart';

void main() => runApp(const EnerbeatApp());

class EnerbeatApp extends StatelessWidget {
  const EnerbeatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ENERBEAT — барабанное шоу №1 в Кыргызстане',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: C.bg,
        fontFamily: 'Manrope',
        colorScheme: ColorScheme.fromSeed(seedColor: C.wine, surface: C.bg),
        splashFactory: NoSplash.splashFactory,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _sc = ScrollController();
  final _extraKey = GlobalKey();
  final _finaleKey = GlobalKey();

  // Плавная прокрутка колесом мыши на ПК.
  double _target = 0;
  int _wheelRun = 0;
  bool _wheeling = false;

  @override
  void dispose() {
    _sc.dispose();
    super.dispose();
  }

  void _onPointerSignal(PointerSignalEvent e) {
    if (e is! PointerScrollEvent || e.kind == PointerDeviceKind.trackpad) return;
    GestureBinding.instance.pointerSignalResolver.register(e, (event) {
      final se = event as PointerScrollEvent;
      if (!_sc.hasClients || se.scrollDelta.dy == 0) return;
      final pos = _sc.position;
      final base = _wheeling ? _target : pos.pixels;
      _target = (base + se.scrollDelta.dy * 1.15).clamp(pos.minScrollExtent, pos.maxScrollExtent);
      _wheeling = true;
      final run = ++_wheelRun;
      _sc
          .animateTo(_target, duration: const Duration(milliseconds: 650), curve: Curves.easeOutCubic)
          .whenComplete(() {
        if (run == _wheelRun) _wheeling = false;
      });
    });
  }

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    _wheeling = false;
    Scrollable.ensureVisible(ctx,
        duration: const Duration(milliseconds: 1300),
        curve: Curves.easeInOutCubic,
        alignment: 0.12);
  }

  @override
  Widget build(BuildContext context) {
    final r = R(context);
    final gap = SizedBox(height: r.wide ? 170 : 110);

    return Scaffold(
      body: ScrollScope(
        controller: _sc,
        child: Stack(
          children: [
            SingleChildScrollView(
              controller: _sc,
              child: Listener(
                onPointerSignal: _onPointerSignal,
                child: Column(
                  children: [
                    const HeroSection(),
                    const AboutSection(),
                    SizedBox(height: r.wide ? 90 : 60),
                    const AfishaSection(),
                    gap,
                    const StorySection(
                      index: '03',
                      title: 'ЭТНО',
                      text: 'ритм, вдохновлённый культурным наследием. Традиции в современном звучании',
                      photos: [
                        'assets/img/b4_199.jpg',
                        'assets/img/b4_206.jpg',
                        'assets/img/b4_212.jpg',
                        'assets/img/b4_187.jpg',
                      ],
                    ),
                    gap,
                    const StorySection(
                      index: '04',
                      title: 'ДЮНА',
                      text: 'музыка, в которой оживает дыхание пустыни',
                      photos: [
                        'assets/img/b5_314.jpg',
                        'assets/img/b5_254.jpg',
                        'assets/img/b5_322.jpg',
                        'assets/img/b5_292.jpg',
                      ],
                    ),
                    SizedBox(height: r.wide ? 90 : 60),
                    DownArrow(onTap: () => _scrollTo(_extraKey)),
                    SizedBox(height: r.wide ? 80 : 50),
                    ExtraSection(key: _extraKey),
                    SizedBox(height: r.wide ? 70 : 50),
                    DownArrow(onTap: () => _scrollTo(_finaleKey)),
                    SizedBox(height: r.wide ? 110 : 70),
                    FinaleSection(key: _finaleKey),
                  ],
                ),
              ),
            ),
            // тонкая бордовая полоска прогресса прокрутки
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _sc,
                  builder: (context, _) {
                    double t = 0;
                    if (_sc.hasClients && _sc.position.hasContentDimensions) {
                      final max = _sc.position.maxScrollExtent;
                      t = max <= 0 ? 0 : (_sc.offset / max).clamp(0.0, 1.0);
                    }
                    return Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: t,
                        child: Container(height: 3, color: C.wine),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

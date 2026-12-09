import 'dart:ui';

import 'package:flutter/material.dart';

/// Палитра: белый, чёрный, глубокий бордовый, светлое золото.
class C {
  static const bg = Color(0xFFFFFFFF);
  static const paper = Color(0xFFF7F4EF);
  static const ink = Color(0xFF0E0D0D);
  static const muted = Color(0xFF5F5955);
  static const wine = Color(0xFF6A0E1B);
  static const wineBright = Color(0xFF8F1D2C);
  static const gold = Color(0xFFC8AA72);
  static const goldSoft = Color(0xFFEFE5CF);
  static const line = Color(0xFFE8E2D9);
}

TextStyle display(double size,
        {Color color = C.ink, double height = 1.0, double spacing = 0}) =>
    TextStyle(
      fontFamily: 'Dela',
      fontSize: size,
      color: color,
      height: height,
      letterSpacing: spacing,
    );

TextStyle body(double size,
        {Color color = C.ink,
        double weight = 500,
        double height = 1.5,
        double spacing = 0}) =>
    TextStyle(
      fontFamily: 'Manrope',
      fontSize: size,
      color: color,
      height: height,
      letterSpacing: spacing,
      fontVariations: [FontVariation('wght', weight)],
    );

/// Выразительная антиква для названий номеров в афише.
TextStyle serif(double size,
        {Color color = C.ink,
        double weight = 500,
        double height = 1.1,
        double spacing = 0}) =>
    TextStyle(
      fontFamily: 'Playfair',
      fontSize: size,
      color: color,
      height: height,
      letterSpacing: spacing,
      fontVariations: [FontVariation('wght', weight)],
    );

/// Лёгкий и спокойный шрифт для описаний номеров.
TextStyle caption(double size,
        {Color? color,
        double weight = 400,
        double height = 1.6,
        double spacing = 0.25}) =>
    TextStyle(
      fontFamily: 'Jost',
      fontSize: size,
      color: color ?? C.ink.withValues(alpha: 0.58),
      height: height,
      letterSpacing: spacing,
      fontVariations: [FontVariation('wght', weight)],
    );

/// Адаптивные размеры.
class R {
  final double w;
  final double h;
  R(BuildContext context)
      : w = MediaQuery.sizeOf(context).width,
        h = MediaQuery.sizeOf(context).height;

  bool get wide => w >= 900;
  double get gutter => wide ? 64 : 20;

  /// Линейная интерполяция размера между телефоном (390) и ПК (1440).
  double fluid(double phone, double desktop) {
    final t = ((w - 390) / (1440 - 390)).clamp(0.0, 1.0);
    return lerpDouble(phone, desktop, t)!;
  }
}

/// Центрирует контент и ограничивает его ширину.
class Frame extends StatelessWidget {
  final Widget child;
  final double max;
  const Frame({super.key, required this.child, this.max = 1240});

  @override
  Widget build(BuildContext context) {
    final r = R(context);
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: max + r.gutter * 2),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: r.gutter),
          child: child,
        ),
      ),
    );
  }
}

/// Позволяет листать горизонтальные галереи мышью на ПК.
class DragEverywhere extends MaterialScrollBehavior {
  const DragEverywhere();
  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();
}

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

/// Маленькая надпись над заголовком: «02 — афиша».
class Eyebrow extends StatelessWidget {
  final String index;
  final String label;
  final bool center;
  const Eyebrow(this.index, this.label, {super.key, this.center = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: center ? MainAxisAlignment.center : MainAxisAlignment.start,
      children: [
        Text(index, style: body(12, color: C.gold, weight: 800, spacing: 2)),
        Container(
          width: 28,
          height: 1,
          margin: const EdgeInsets.symmetric(horizontal: 10),
          color: C.gold,
        ),
        Text(label, style: body(12, color: C.muted, weight: 600, spacing: 2)),
      ],
    );
  }
}

/// Позволяет листать горизонтальные галереи мышью на ПК.
class DragEverywhere extends MaterialScrollBehavior {
  const DragEverywhere();
  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();
}

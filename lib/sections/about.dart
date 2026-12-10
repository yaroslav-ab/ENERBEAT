import 'package:flutter/material.dart';

import '../motion.dart';
import '../photo_viewer.dart';
import '../theme.dart';

/// Блок 2: «ENERBEAT —» + описание, справа фото барабанов.
class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final r = R(context);

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Reveal(
          child: Text('ENERBEAT —', style: display(r.fluid(40, 76))),
        ),
        SizedBox(height: r.wide ? 22 : 14),
        Reveal(
          delay: const Duration(milliseconds: 240),
          child: Text(
            'профессиональное барабанное шоу, объединяющее музыку, движение и яркие сценические образы',
            style: body(r.fluid(18, 24), weight: 500, height: 1.45, color: C.ink),
          ),
        ),
        const SizedBox(height: 28),
        Reveal(
          delay: const Duration(milliseconds: 360),
          from: const Offset(-40, 0),
          child: Container(width: 72, height: 3, color: C.wine),
        ),
      ],
    );

    final photo = Reveal(
      delay: const Duration(milliseconds: 200),
      from: const Offset(60, 30),
      blur: 18,
      child: AspectRatio(
        aspectRatio: r.wide ? 1.12 : 1.45,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // золотая рамка со смещением — асимметричный акцент
            Positioned(
              left: -14,
              top: 14,
              right: 14,
              bottom: -14,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: C.gold, width: 1.2),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(90),
                    bottomRight: Radius.circular(14),
                    topRight: Radius.circular(14),
                    bottomLeft: Radius.circular(14),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(90),
                  bottomRight: Radius.circular(14),
                  topRight: Radius.circular(14),
                  bottomLeft: Radius.circular(14),
                ),
                child: MouseRegion(
                  cursor: SystemMouseCursors.zoomIn,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => openPhotoViewer(
                      context,
                      photos: const ['assets/img/b2_drum.jpg'],
                    ),
                    child: Image.asset('assets/img/b2_drum.jpg',
                        fit: BoxFit.cover, alignment: const Alignment(0.55, 0)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    // Белый «лист» с закруглением наезжает на фото первого блока.
    return Transform.translate(
      offset: Offset(0, r.wide ? -90 : -48),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(r.wide ? 72 : 36),
            topRight: Radius.circular(r.wide ? 72 : 36),
          ),
        ),
        padding: EdgeInsets.only(top: r.wide ? 80 : 40),
        child: Frame(
          child: r.wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: Padding(padding: const EdgeInsets.only(top: 20), child: text)),
                    const SizedBox(width: 72),
                    Expanded(
                      flex: 6,
                      child: Padding(padding: const EdgeInsets.only(top: 40), child: photo),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    text,
                    const SizedBox(height: 40),
                    Padding(padding: const EdgeInsets.only(left: 34), child: photo),
                  ],
                ),
        ),
      ),
    );
  }
}

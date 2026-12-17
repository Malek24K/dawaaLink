import 'package:flutter/material.dart';

class BrandMark extends StatelessWidget {
  final double size;
  final VoidCallback? onTap;
  const BrandMark({super.key, this.size = 48, this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget mark = Container(
      width: size, height: size,
      padding: EdgeInsets.all(size * 0.15),
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft,
          colors: [cs.primary, Color.alphaBlend(Colors.black.withAlpha(30), cs.primary)]),
        border: Border.all(color: cs.onPrimary.withAlpha(40)),
        boxShadow: [BoxShadow(color: cs.primary.withAlpha(22), blurRadius: 14, offset: const Offset(0, 4))],
        borderRadius: BorderRadius.circular(size * 0.30),
      ),
      child: Image.asset(
        'assets/pharmacy_caduceus_logo_clean.png',
        fit: BoxFit.contain,
        semanticLabel: 'شعار دواء لينك',
        errorBuilder: (_, __, ___) => Icon(
          Icons.local_pharmacy_rounded,
          color: cs.onPrimary,
          size: size * 0.52,
          semanticLabel: 'أيقونة الصيدلية',
        ),
      ),
    );
    if (onTap != null) {
      mark = InkWell(onTap: onTap, borderRadius: BorderRadius.circular(size * 0.30), child: mark);
    }
    return mark;
  }
}

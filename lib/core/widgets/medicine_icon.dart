import 'package:flutter/material.dart';
import '../../models.dart';
class MedicineIcon extends StatelessWidget {
  final Medicine medicine;
  final double size;
  final Color? color;
  final bool showBackground;
  const MedicineIcon({super.key, required this.medicine, this.size = 26, this.color, this.showBackground = true});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final category = medicine.categoryEnum;
    final tone = color ?? (cs.brightness == Brightness.dark
      ? Color.lerp(category.color, Colors.white, .42)! : Color.lerp(category.color, Colors.black, .22)!);
    final icon = Icon(category.icon, size: size, color: tone);
    return ExcludeSemantics(child: showBackground ? Container(width: size * 2.15, height: size * 2.15,
      alignment: Alignment.center, decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [
          Color.alphaBlend(tone.withAlpha(28), cs.surfaceContainerLow),
          Color.alphaBlend(tone.withAlpha(12), cs.surfaceContainerLow),
        ]),
        border: Border.all(color: tone.withAlpha(24)),
        borderRadius: BorderRadius.circular(size * .65)), child: icon) : icon);
  }
}

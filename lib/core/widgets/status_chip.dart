import 'package:flutter/material.dart';
import '../../models.dart';
class StatusChip extends StatelessWidget {
  final ReservationStatus status;
  const StatusChip({super.key, required this.status});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tone = cs.brightness == Brightness.dark ? Color.lerp(status.color, Colors.white, .55)! : status.color;
    return Container(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
      decoration: BoxDecoration(
        color: cs.brightness == Brightness.dark ? Color.alphaBlend(tone.withAlpha(25), cs.surfaceContainerLow) : status.bgColor,
        border: Border.all(color: tone.withAlpha(40)), borderRadius: BorderRadius.circular(999)),
      child: Text.rich(TextSpan(children: [
        WidgetSpan(alignment: PlaceholderAlignment.middle, child: Padding(
          padding: const EdgeInsetsDirectional.only(end: 6), child: Icon(status.icon, size: 17, color: tone))),
        TextSpan(text: status.label),
      ]), style: Theme.of(context).textTheme.labelMedium?.copyWith(color: tone)));
  }
}

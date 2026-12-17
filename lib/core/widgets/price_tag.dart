import 'package:flutter/material.dart';
import '../formatters.dart';
class PriceTag extends StatelessWidget {
  final double price;
  final double? oldPrice;
  final bool large;
  const PriceTag({super.key, required this.price, this.oldPrice, this.large = false});
  @override
  Widget build(BuildContext context) => Wrap(spacing: 10, runSpacing: 4,
    crossAxisAlignment: WrapCrossAlignment.center, children: [
    Text(formatPrice(price), style: (large ? Theme.of(context).textTheme.headlineSmall : Theme.of(context).textTheme.titleMedium)
      ?.copyWith(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w800)),
    if (oldPrice != null && oldPrice!.isFinite && oldPrice! > price && price > 0)
      Text(formatPrice(oldPrice!), style: Theme.of(context).textTheme.bodySmall?.copyWith(
        decoration: TextDecoration.lineThrough, decorationColor: Theme.of(context).colorScheme.onSurfaceVariant)),
  ]);
}

import 'package:flutter/material.dart';
class LoadingState extends StatelessWidget {
  final String? message;
  const LoadingState({super.key, this.message});
  @override
  Widget build(BuildContext context) => Center(child: SingleChildScrollView(
    padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 80, height: 80, padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(28)),
        child: const CircularProgressIndicator(strokeWidth: 3, semanticsLabel: 'جارٍ التحميل')),
      const SizedBox(height: 20), Text(message ?? 'جارٍ تحميل البيانات…', textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
    ])));
}

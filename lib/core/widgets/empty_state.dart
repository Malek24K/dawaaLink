import 'package:flutter/material.dart';

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  const EmptyState({super.key, this.icon = Icons.inbox_outlined, required this.title,
    this.message, this.actionLabel, this.onAction});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(child: SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ExcludeSemantics(child: Container(width: 104, height: 104,
            padding: const EdgeInsets.all(14), decoration: BoxDecoration(
              color: cs.primaryContainer.withAlpha(90), shape: BoxShape.circle),
            child: Container(decoration: BoxDecoration(color: cs.primaryContainer,
              shape: BoxShape.circle, border: Border.all(color: cs.primary.withAlpha(25))),
              child: Icon(icon, size: 38, color: cs.primary)))),
          const SizedBox(height: 24),
          Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
          if (message != null) ...[const SizedBox(height: 10), Text(message!, textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant))],
          if (onAction != null && actionLabel != null) ...[
            const SizedBox(height: 22), OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ]))));
  }
}

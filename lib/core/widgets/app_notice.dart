import 'package:flutter/material.dart';
class AppNotice extends StatelessWidget {
  final String message;
  final bool isError;
  final IconData icon;
  const AppNotice(this.message, {super.key, this.isError = false, this.icon = Icons.info_outline});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final foreground = isError ? cs.onErrorContainer : cs.onSecondaryContainer;
    return Semantics(liveRegion: isError, child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), decoration: BoxDecoration(
        color: isError ? cs.errorContainer : cs.secondaryContainer,
        border: Border.all(color: foreground.withAlpha(21)),
        borderRadius: BorderRadius.circular(20)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.only(top: 2),
          child: Icon(isError ? Icons.error_outline : icon, size: 22, color: foreground)),
        const SizedBox(width: 12), Expanded(child: Text(message,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: foreground, fontSize: 14))),
      ])));
  }
}

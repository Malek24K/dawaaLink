import 'package:flutter/material.dart';

/// Keeps the existing independent filter/results scrolling behaviour.
class FilterResultsLayout extends StatelessWidget {
  final List<Widget> filters;
  final Widget results;
  const FilterResultsLayout({super.key, required this.filters, required this.results});
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
    final cs = Theme.of(context).colorScheme;
    return Column(children: [
      ConstrainedBox(constraints: BoxConstraints(maxHeight: constraints.maxHeight * 0.55),
        child: DecoratedBox(decoration: BoxDecoration(color: cs.surfaceContainerLow,
          border: Border(bottom: BorderSide(color: cs.outlineVariant))),
          child: SingleChildScrollView(primary: false,
            child: Padding(padding: const EdgeInsets.only(bottom: 8),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: filters))))),
      Expanded(child: Padding(padding: const EdgeInsets.only(top: 12), child: results)),
    ]);
  });
}

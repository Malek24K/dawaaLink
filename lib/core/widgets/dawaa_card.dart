import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class DawaaCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final Gradient? gradient;
  final double? elevation;
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;
  final EdgeInsets? margin;
  final List<BoxShadow>? shadow;
  final Clip clipBehavior;
  final Color? borderColor;
  const DawaaCard({super.key, required this.child, this.padding = const EdgeInsets.all(18),
    this.color, this.gradient, this.elevation, this.onTap, this.borderRadius,
    this.margin, this.shadow, this.clipBehavior = Clip.antiAlias, this.borderColor});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final radius = borderRadius ?? BorderRadius.circular(24);
    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: DecoratedBox(
        decoration: BoxDecoration(borderRadius: radius, boxShadow: shadow ?? [
          BoxShadow(color: Colors.black.withAlpha(cs.brightness == Brightness.dark ? 28 : 10),
            blurRadius: 24, offset: const Offset(0, 8)),
        ]),
        child: Material(
          color: color ?? cs.surfaceContainerLow,
          surfaceTintColor: Colors.transparent,
          elevation: elevation ?? 0,
          shape: RoundedRectangleBorder(borderRadius: radius,
            side: BorderSide(color: borderColor ?? cs.outlineVariant.withAlpha(150))),
          clipBehavior: clipBehavior,
          child: Ink(
            decoration: BoxDecoration(gradient: gradient),
            child: InkWell(
              onTap: onTap, borderRadius: radius,
              hoverColor: cs.primary.withAlpha(9), splashColor: cs.primary.withAlpha(17),
              child: Padding(padding: padding, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// Presentation-only hero. Text, actions and data are always supplied by callers.
class DawaaHero extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const DawaaHero({super.key, required this.child, this.padding = const EdgeInsets.all(24)});
  @override
  Widget build(BuildContext context) => DawaaCard(
    padding: EdgeInsets.zero, borderColor: Colors.transparent,
    gradient: const LinearGradient(begin: AlignmentDirectional.topStart,
      end: AlignmentDirectional.bottomEnd, colors: AppColors.gradientTeal),
    borderRadius: BorderRadius.circular(32),
    child: Stack(children: [
      PositionedDirectional(top: -70, end: -60, child: ExcludeSemantics(child: IgnorePointer(
        child: Container(width: 220, height: 220, decoration: BoxDecoration(
          shape: BoxShape.circle, border: Border.all(color: Colors.white.withAlpha(16), width: 34))),
      ))),
      PositionedDirectional(top: 54, end: 92, child: ExcludeSemantics(child: IgnorePointer(
        child: Container(width: 14, height: 14, decoration: BoxDecoration(
          shape: BoxShape.circle, color: Colors.white.withAlpha(46))),
      ))),
      PositionedDirectional(bottom: -95, start: -70, child: ExcludeSemantics(child: IgnorePointer(
        child: Container(width: 210, height: 210, decoration: BoxDecoration(
          shape: BoxShape.circle, color: Colors.white.withAlpha(6))),
      ))),
      Padding(padding: padding, child: IconTheme.merge(
        data: const IconThemeData(color: Colors.white),
        child: DefaultTextStyle.merge(style: const TextStyle(color: Colors.white), child: child))),
    ]),
  );
}

/// A visual container for an existing icon; never derives domain information.
class DawaaIconTile extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color? color;
  const DawaaIconTile({super.key, required this.icon, this.size = 48, this.color});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tone = color ?? cs.primary;
    return ExcludeSemantics(child: Container(
      width: size, height: size, alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Color.alphaBlend(tone.withAlpha(26), cs.surfaceContainerLow),
        borderRadius: BorderRadius.circular(size * .34),
        border: Border.all(color: tone.withAlpha(30)),
      ),
      child: Icon(icon, size: size * .47, color: tone),
    ));
  }
}

/// Keeps the exact child order and content, only changes the number of columns.
class DawaaResponsiveCards extends StatelessWidget {
  final List<Widget> children;
  const DawaaResponsiveCards({super.key, required this.children});
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
    final columns = constraints.maxWidth >= 760 && MediaQuery.textScalerOf(context).scale(16) <= 24 ? 2 : 1;
    final width = columns == 1 ? constraints.maxWidth : (constraints.maxWidth - 16) / 2;
    return Wrap(spacing: 16, runSpacing: 0, children: [
      for (final child in children) SizedBox(width: width, child: child),
    ]);
  });
}

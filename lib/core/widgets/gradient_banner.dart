import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Optional branded banner. Decorative gradients are darkened behind white text;
/// the application does not use this component to suggest unverified offers.
class GradientBanner extends StatelessWidget {
  final String title;
  final String? subtitle, buttonLabel;
  final VoidCallback? onTap;
  final List<Color> gradient;
  final IconData icon;
  final Widget? trailing;
  const GradientBanner({super.key, required this.title, this.subtitle, this.buttonLabel,
    this.onTap, this.gradient = AppColors.gradientTeal, this.icon = Icons.info_outline, this.trailing});
  @override
  Widget build(BuildContext context) {
    final source = gradient.length >= 2 ? gradient : AppColors.gradientTeal;
    final colors = source.map((color) => Color.alphaBlend(const Color(0x26000000), color)).toList();
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Material(
      borderRadius: BorderRadius.circular(28), clipBehavior: Clip.antiAlias,
      child: Ink(decoration: BoxDecoration(gradient: LinearGradient(colors: colors)),
        child: InkWell(onTap: onTap, child: Padding(padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, color: Colors.white, size: 28), const SizedBox(height: 12),
            Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white)),
            if (subtitle != null) ...[const SizedBox(height: 8), Text(subtitle!, style: const TextStyle(color: Colors.white))],
            if (buttonLabel != null && onTap != null) ...[const SizedBox(height: 16),
              FilledButton(style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: colors.first),
                onPressed: onTap, child: Text(buttonLabel!))],
            if (trailing != null) ...[const SizedBox(height: 16), trailing!],
          ]))))));
  }
}

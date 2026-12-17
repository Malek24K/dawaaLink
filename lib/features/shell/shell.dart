import 'package:flutter/material.dart';
import '../home/Youth_home_screen.dart';
import '../search/search_screen.dart';
import '../orders/orders_screen.dart';
import '../profile/profile_screen.dart';
import '../../core/widgets/brand_mark.dart';

class AdvancedModeShell extends StatefulWidget {
  const AdvancedModeShell({super.key});
  @override
  State<AdvancedModeShell> createState() => _AdvancedModeShellState();
}
class _AdvancedModeShellState extends State<AdvancedModeShell> {
  int _index = 0;
  final List<Widget?> _pages = List<Widget?>.filled(4, null);
  static const _labels = ['الرئيسية', 'البحث', 'حجوزاتي', 'حسابي'];
  static const _icons = [Icons.home_outlined, Icons.search, Icons.receipt_long_outlined, Icons.person_outline];
  @override
  void initState() { super.initState(); _pages[0] = _create(0); }
  Widget _create(int index) => switch (index) {
    0 => YouthHomeScreen(onSearchTap: () => _select(1), onOrdersTap: () => _select(2)),
    1 => const YouthSearchScreen(), 2 => const OrdersScreen(), _ => const ProfileScreen(),
  };
  void _select(int index) => setState(() { _pages[index] ??= _create(index); _index = index; });

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
    final wide = constraints.maxWidth >= 840;
    final cs = Theme.of(context).colorScheme;
    const selectedIcons = [Icons.home_rounded, Icons.search_rounded, Icons.receipt_long_rounded, Icons.person_rounded];
    return Scaffold(body: Row(children: [
      if (wide) Material(color: cs.surfaceContainerLow, child: SafeArea(
        child: NavigationRail(selectedIndex: _index, onDestinationSelected: _select,
          minWidth: 106, groupAlignment: -0.65,
          leading: const Padding(padding: EdgeInsets.only(top: 12, bottom: 28), child: BrandMark(size: 48)),
          labelType: NavigationRailLabelType.all,
          destinations: [for (int i = 0; i < 4; i++) NavigationRailDestination(
            icon: Icon(_icons[i]), selectedIcon: Icon(selectedIcons[i]), label: Text(_labels[i]))]))),
      if (wide) const VerticalDivider(width: 1),
      Expanded(child: IndexedStack(index: _index,
        children: [for (int i = 0; i < 4; i++) TickerMode(enabled: i == _index, child: _pages[i] ?? const SizedBox.shrink())])),
    ]), bottomNavigationBar: wide ? null : DecoratedBox(
      decoration: BoxDecoration(color: cs.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(16), blurRadius: 28, offset: const Offset(0, -6))]),
      child: NavigationBar(selectedIndex: _index,
        onDestinationSelected: _select, destinations: [
          for (int i = 0; i < 4; i++) NavigationDestination(
            icon: Icon(_icons[i]), selectedIcon: Icon(selectedIcons[i]), label: _labels[i]),
        ])));
  });
}

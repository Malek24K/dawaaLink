import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();
  static ThemeData get light => _build(AppColors.light);
  static ThemeData get dark => _build(AppColors.dark);

  static ThemeData _build(ColorScheme colors) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      brightness: colors.brightness,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
    const shape = StadiumBorder();
    final text = base.textTheme.copyWith(
      headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, height: 1.45, letterSpacing: 0, color: colors.onSurface),
      headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, height: 1.45, letterSpacing: 0, color: colors.onSurface),
      headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, height: 1.45, letterSpacing: 0, color: colors.onSurface),
      titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, height: 1.5, letterSpacing: 0, color: colors.onSurface),
      titleMedium: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, height: 1.5, letterSpacing: 0, color: colors.onSurface),
      titleSmall: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, height: 1.5, letterSpacing: 0, color: colors.onSurface),
      bodyLarge: TextStyle(fontSize: 16, height: 1.65, letterSpacing: 0, color: colors.onSurface),
      bodyMedium: TextStyle(fontSize: 15, height: 1.65, letterSpacing: 0, color: colors.onSurface),
      bodySmall: TextStyle(fontSize: 13, height: 1.6, letterSpacing: 0, color: colors.onSurfaceVariant),
      labelLarge: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, height: 1.4, letterSpacing: 0),
      labelMedium: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, height: 1.4, letterSpacing: 0),
      labelSmall: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, height: 1.4, letterSpacing: 0),
    );
    OutlineInputBorder fieldBorder(Color color, [double width = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: color, width: width));
    return base.copyWith(
      scaffoldBackgroundColor: colors.surface,
      textTheme: text,
      iconTheme: IconThemeData(color: colors.onSurfaceVariant, size: 24),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0, scrolledUnderElevation: 0, centerTitle: false,
        toolbarHeight: 68, titleSpacing: 20,
        titleTextStyle: text.titleLarge,
        iconTheme: IconThemeData(color: colors.onSurface, size: 24),
        actionsIconTheme: IconThemeData(color: colors.primary, size: 24),
      ),
      cardTheme: CardThemeData(
        color: colors.surfaceContainerLow, surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero, elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: colors.outlineVariant.withAlpha(170))),
      ),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
        minimumSize: const Size(0, 54),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        textStyle: text.labelLarge, shape: shape,
      )),
      elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(
        minimumSize: const Size(0, 54), elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        backgroundColor: colors.primaryContainer, foregroundColor: colors.onPrimaryContainer,
        textStyle: text.labelLarge, shape: shape,
      )),
      outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        side: BorderSide(color: colors.outlineVariant),
        foregroundColor: colors.primary, textStyle: text.labelLarge, shape: shape,
      )),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(
        minimumSize: const Size(48, 48), textStyle: text.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      )),
      iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      )),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: colors.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        prefixIconColor: colors.primary, suffixIconColor: colors.onSurfaceVariant,
        labelStyle: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
        hintStyle: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
        floatingLabelStyle: text.labelLarge?.copyWith(color: colors.primary),
        helperStyle: text.bodySmall, errorMaxLines: 3, helperMaxLines: 3,
        border: fieldBorder(colors.outlineVariant),
        enabledBorder: fieldBorder(colors.outlineVariant),
        disabledBorder: fieldBorder(colors.outlineVariant.withAlpha(130)),
        focusedBorder: fieldBorder(colors.primary, 1.7),
        errorBorder: fieldBorder(colors.error),
        focusedErrorBorder: fieldBorder(colors.error, 1.7),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surfaceContainerLow,
        selectedColor: colors.primaryContainer,
        disabledColor: colors.surfaceContainer,
        checkmarkColor: colors.primary,
        side: BorderSide(color: colors.outlineVariant),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
        labelStyle: text.labelMedium?.copyWith(color: colors.onSurface),
        secondaryLabelStyle: text.labelMedium?.copyWith(color: colors.onPrimaryContainer),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(0, 52)),
          padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12, vertical: 13)),
          textStyle: WidgetStatePropertyAll(text.labelLarge),
          backgroundColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected)
            ? colors.primaryContainer : colors.surfaceContainerLow),
          foregroundColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.disabled)
            ? colors.onSurface.withAlpha(97) : states.contains(WidgetState.selected)
              ? colors.onPrimaryContainer : colors.onSurfaceVariant),
          side: WidgetStatePropertyAll(BorderSide(color: colors.outlineVariant)),
          shape: WidgetStatePropertyAll(shape),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 76, elevation: 0,
        backgroundColor: colors.surfaceContainerLow, surfaceTintColor: Colors.transparent,
        indicatorColor: colors.primaryContainer,
        indicatorShape: const StadiumBorder(),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) => text.labelSmall!.copyWith(
          color: states.contains(WidgetState.selected) ? colors.primary : colors.onSurfaceVariant,
          fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500)),
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
          color: states.contains(WidgetState.selected) ? colors.primary : colors.onSurfaceVariant, size: 24)),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: colors.surfaceContainerLow, elevation: 0,
        indicatorColor: colors.primaryContainer,
        indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        selectedIconTheme: IconThemeData(color: colors.primary),
        unselectedIconTheme: IconThemeData(color: colors.onSurfaceVariant),
        selectedLabelTextStyle: text.labelMedium?.copyWith(color: colors.primary),
        unselectedLabelTextStyle: text.labelMedium?.copyWith(color: colors.onSurfaceVariant),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: colors.primary, unselectedLabelColor: colors.onSurfaceVariant,
        labelStyle: text.labelLarge, unselectedLabelStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w500),
        dividerColor: colors.outlineVariant, indicatorSize: TabBarIndicatorSize.tab,
        indicator: UnderlineTabIndicator(borderSide: BorderSide(color: colors.primary, width: 3),
          insets: const EdgeInsets.symmetric(horizontal: 20)),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colors.primary, textColor: colors.onSurface,
        selectedColor: colors.onPrimaryContainer, selectedTileColor: colors.primaryContainer,
        contentPadding: const EdgeInsetsDirectional.symmetric(horizontal: 14, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titleTextStyle: text.titleSmall, subtitleTextStyle: text.bodySmall,
      ),
      dividerTheme: DividerThemeData(color: colors.outlineVariant, thickness: 1, space: 24),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surfaceContainerLow, surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: text.titleLarge, contentTextStyle: text.bodyMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surfaceContainerLow, surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
        clipBehavior: Clip.antiAlias,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.primary, linearTrackColor: colors.primaryContainer,
        circularTrackColor: colors.primaryContainer,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.primary, selectionColor: colors.primary.withAlpha(50),
        selectionHandleColor: colors.primary,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating, elevation: 4,
        backgroundColor: colors.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(color: colors.onInverseSurface),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

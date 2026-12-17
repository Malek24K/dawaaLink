import 'package:flutter/material.dart';

/// Material 3 spacing tokens (8dp grid) + pharmacy-specific tokens.
class Spacing {
  Spacing._();

  // ─── Base Spacing ───
  static const double xs   = 4;
  static const double sm   = 8;
  static const double md   = 16;
  static const double lg   = 24;
  static const double xl   = 32;
  static const double xxl  = 48;
  static const double xxxl = 64;

  // ─── Screen Padding ───
  static const EdgeInsets screenPadding = EdgeInsets.all(20);
  static const EdgeInsets screenHorizontal = EdgeInsets.symmetric(horizontal: 20);
  static const EdgeInsets screenVertical   = EdgeInsets.symmetric(vertical: md);

  // ─── Card Padding ───
  static const EdgeInsets cardPadding = EdgeInsets.all(md);
  static const EdgeInsets cardPaddingSmall = EdgeInsets.all(sm);
  static const EdgeInsets cardPaddingLarge = EdgeInsets.all(lg);

  // ─── List Gaps ───
  static const EdgeInsets listGap       = EdgeInsets.only(bottom: md);
  static const EdgeInsets listGapSmall  = EdgeInsets.only(bottom: sm);
  static const EdgeInsets listGapLarge  = EdgeInsets.only(bottom: lg);
  static const double itemGap           = md;
  static const double sectionGap        = xl;

  // ─── Section Padding ───
  static const EdgeInsets sectionPadding = EdgeInsets.symmetric(vertical: lg, horizontal: md);
  static const EdgeInsets sectionPaddingSmall = EdgeInsets.symmetric(vertical: md, horizontal: md);

  // ─── Radius Tokens ───
  static const double radiusXs  = 8;
  static const double radiusSm  = 12;
  static const double radiusMd  = 18;
  static const double radiusLg  = 22;
  static const double radiusXl  = 28;
  static const double radiusFull = 999;

  // ─── Shadow ───
  static const List<BoxShadow> cardShadowLight = [
    BoxShadow(
      color: Color(0x0D000000), // 5% black
      blurRadius: 10,
      offset: Offset(0, 4),
    ),
  ];
  static const List<BoxShadow> cardShadowMedium = [
    BoxShadow(
      color: Color(0x14000000), // 8% black
      blurRadius: 20,
      offset: Offset(0, 8),
    ),
  ];
  static const List<BoxShadow> cardShadowNone = [];

  // ─── Helpers ───
  static SizedBox get gapXs   => const SizedBox(width: xs,  height: xs);
  static SizedBox get gapSm   => const SizedBox(width: sm,  height: sm);
  static SizedBox get gapMd   => const SizedBox(width: md,  height: md);
  static SizedBox get gapLg   => const SizedBox(width: lg,  height: lg);
  static SizedBox get gapXl   => const SizedBox(width: xl,  height: xl);
  static SizedBox get gapXxl  => const SizedBox(width: xxl, height: xxl);

  static const EdgeInsets horizontal = screenHorizontal;
}
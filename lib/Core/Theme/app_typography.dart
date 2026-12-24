import 'package:flutter/material.dart';

/// Shared type scale and font weights used across TowTrackWhiz.
abstract final class AppTypography {
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semibold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;

  static const double displayLargeSize = 32;
  static const double displayMediumSize = 28;
  static const double displaySmallSize = 24;
  static const double pageTitleSize = 20;
  static const double sectionTitleSize = 18;
  static const double cardTitleSize = 16;
  static const double buttonSize = 16;
  static const double bodySize = 14;
  static const double supportingSize = 12;
  static const double captionSize = 11;
  static const double eyebrowSize = 10;
}

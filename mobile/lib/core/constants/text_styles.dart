import 'package:flutter/material.dart';
import 'colors.dart';

/// Typography system using Playfair Display (display/italic) + DM Sans (body/UI)
/// Add to pubspec.yaml:
///   fonts:
///     - family: Playfair Display
///       fonts:
///         - asset: assets/fonts/PlayfairDisplay-Regular.ttf
///         - asset: assets/fonts/PlayfairDisplay-Italic.ttf
///           style: italic
///         - asset: assets/fonts/PlayfairDisplay-Bold.ttf
///           weight: 700
///         - asset: assets/fonts/PlayfairDisplay-BoldItalic.ttf
///           weight: 700
///           style: italic
///     - family: DM Sans
///       fonts:
///         - asset: assets/fonts/DMSans-Light.ttf
///           weight: 300
///         - asset: assets/fonts/DMSans-Regular.ttf
///         - asset: assets/fonts/DMSans-Medium.ttf
///           weight: 500
///         - asset: assets/fonts/DMSans-SemiBold.ttf
///           weight: 600
///         - asset: assets/fonts/DMSans-Bold.ttf
///           weight: 700
class SEText {
  SEText._();

  static TextStyle display(
    double sw, {
    bool isTablet = false,
    bool italic = false,
  }) => TextStyle(
    fontFamily: 'Playfair Display',
    fontSize: isTablet ? sw * 0.060 : sw * 0.072,
    fontWeight: FontWeight.w700,
    fontStyle: italic ? FontStyle.italic : FontStyle.normal,
    color: SEColors.textPrimary,
    height: 1.15,
    letterSpacing: -0.5,
  );

  static TextStyle heading(double sw, {bool isTablet = false}) => TextStyle(
    fontFamily: 'DM Sans',
    fontSize: isTablet ? sw * 0.042 : sw * 0.052,
    fontWeight: FontWeight.w700,
    color: SEColors.textPrimary,
    letterSpacing: -0.3,
  );

  static TextStyle title(double sw, {bool isTablet = false}) => TextStyle(
    fontFamily: 'DM Sans',
    fontSize: isTablet ? sw * 0.035 : sw * 0.042,
    fontWeight: FontWeight.w600,
    color: SEColors.textPrimary,
  );

  static TextStyle body(double sw, {bool isTablet = false}) => TextStyle(
    fontFamily: 'DM Sans',
    fontSize: isTablet ? sw * 0.030 : sw * 0.038,
    fontWeight: FontWeight.w400,
    color: SEColors.textSecondary,
    height: 1.5,
  );

  static TextStyle label(double sw, {bool isTablet = false}) => TextStyle(
    fontFamily: 'DM Sans',
    fontSize: isTablet ? sw * 0.022 : sw * 0.028,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.4,
    color: SEColors.textSecondary,
  );

  static TextStyle amount(double sw, {bool isTablet = false}) => TextStyle(
    fontFamily: 'Playfair Display',
    fontSize: isTablet ? sw * 0.058 : sw * 0.068,
    fontWeight: FontWeight.w700,
    color: SEColors.textPrimary,
    letterSpacing: -1.0,
  );

  static TextStyle caption(double sw, {bool isTablet = false}) => TextStyle(
    fontFamily: 'DM Sans',
    fontSize: isTablet ? sw * 0.024 : sw * 0.030,
    fontWeight: FontWeight.w400,
    color: SEColors.textSecondary,
  );

  static TextStyle button(double sw, {bool isTablet = false}) => TextStyle(
    fontFamily: 'DM Sans',
    fontSize: isTablet ? sw * 0.030 : sw * 0.038,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );
}

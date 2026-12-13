import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography helper pairing `Plus Jakarta Sans` (Latin/ES/EN UI)
/// and `Cairo` (crisp RTL Arabic), while staying safe under `flutter test`.
abstract final class SolaraTypography {
  static bool get _isFlutterTest {
    try {
      return Platform.environment.containsKey('FLUTTER_TEST');
    } catch (_) {
      return false;
    }
  }

  static TextTheme buildLatinTextTheme(TextTheme base, Color textColor) {
    final colored = base.apply(bodyColor: textColor, displayColor: textColor);
    if (_isFlutterTest) {
      return colored.apply(fontFamily: 'PlusJakartaSans');
    }
    return GoogleFonts.plusJakartaSansTextTheme(colored);
  }

  static TextStyle latin({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    if (_isFlutterTest) {
      return TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );
    }
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle arabic({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
  }) {
    if (_isFlutterTest) {
      return TextStyle(
        fontFamily: 'Cairo',
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height ?? 1.45,
      );
    }
    return GoogleFonts.cairo(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height ?? 1.45,
    );
  }
}

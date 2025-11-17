import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData lightTheme = FlexThemeData.light(
    scheme: FlexScheme.blue,
    useMaterial3: true,

    // Meilleure gestion des surfaces
    surfaceMode: FlexSurfaceMode.levelSurfacesLowScaffold,
    blendLevel: 12,

    appBarElevation: 0.2,
    fontFamily: GoogleFonts.poppins().fontFamily,

    // Override global tokens
    subThemesData: const FlexSubThemesData(
      defaultRadius: 14,
      elevatedButtonRadius: 14,
      outlinedButtonRadius: 14,
      inputDecoratorRadius: 14,
      inputDecoratorUnfocusedHasBorder: true,
      inputDecoratorBorderType: FlexInputBorderType.outline,
    ),
  );

  static ThemeData darkTheme = FlexThemeData.dark(
    scheme: FlexScheme.blue,
    useMaterial3: true,

    surfaceMode: FlexSurfaceMode.levelSurfacesLowScaffold,
    blendLevel: 12,

    appBarElevation: 0.2,
    fontFamily: GoogleFonts.poppins().fontFamily,

    subThemesData: const FlexSubThemesData(
      defaultRadius: 14,
      elevatedButtonRadius: 14,
      outlinedButtonRadius: 14,
      inputDecoratorRadius: 14,
      inputDecoratorUnfocusedHasBorder: true,
      inputDecoratorBorderType: FlexInputBorderType.outline,
    ),
  );
}

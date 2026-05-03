import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const kAdminSeedColor = Color(0xFF1E40AF); // admin blue

class AdminTheme {
  AdminTheme._();

  static ThemeData light() {
    final cs = ColorScheme.fromSeed(
      seedColor: kAdminSeedColor,
      brightness: Brightness.light,
    );
    return _base(cs);
  }

  static ThemeData dark() {
    final cs = ColorScheme.fromSeed(
      seedColor: kAdminSeedColor,
      brightness: Brightness.dark,
    );
    return _base(cs);
  }

  static ThemeData _base(ColorScheme cs) {
    final tt = GoogleFonts.robotoTextTheme();
    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      textTheme: tt,
      appBarTheme: AppBarTheme(
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 1,
        titleTextStyle: GoogleFonts.roboto(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: cs.onSurface,
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: cs.surfaceContainerLow,
        selectedIconTheme: IconThemeData(color: cs.primary),
        unselectedIconTheme:
            IconThemeData(color: cs.onSurface.withValues(alpha: 0.55)),
        labelType: NavigationRailLabelType.all,
        selectedLabelTextStyle: GoogleFonts.roboto(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: cs.primary,
        ),
        unselectedLabelTextStyle: GoogleFonts.roboto(
          fontSize: 12,
          color: cs.onSurface.withValues(alpha: 0.55),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.5)),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        isDense: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: cs.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: cs.outline.withValues(alpha: 0.5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: cs.primary, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: GoogleFonts.roboto(fontWeight: FontWeight.w600),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      dividerTheme: DividerThemeData(
        color: cs.outlineVariant.withValues(alpha: 0.4),
        thickness: 1,
      ),
      dataTableTheme: DataTableThemeData(
        headingTextStyle: GoogleFonts.roboto(
          fontWeight: FontWeight.w600,
          fontSize: 13,
          color: cs.onSurface,
        ),
        dataTextStyle: GoogleFonts.roboto(fontSize: 13, color: cs.onSurface),
        headingRowColor: WidgetStateProperty.all(
          cs.surfaceContainerLow,
        ),
      ),
    );
  }
}

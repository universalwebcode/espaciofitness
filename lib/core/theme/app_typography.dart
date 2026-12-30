import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Tipografia: Plus Jakarta Sans en titulos, Inter en texto.
abstract final class AppTypography {
  static TextTheme textTheme({
    required Color text,
    required Color secondary,
  }) {
    final TextStyle title = GoogleFonts.plusJakartaSans(
      color: text,
      fontWeight: FontWeight.w600,
      height: 1.4,
    );
    final TextStyle body = GoogleFonts.inter(
      color: text,
      fontWeight: FontWeight.w400,
      height: 1.5,
    );
    final TextStyle secondaryBody = GoogleFonts.inter(
      color: secondary,
      fontWeight: FontWeight.w400,
      height: 1.45,
    );

    return TextTheme(
      displayLarge: title.copyWith(fontSize: 28),
      displayMedium: title.copyWith(fontSize: 28),
      displaySmall: title.copyWith(fontSize: 24),
      headlineLarge: title.copyWith(fontSize: 28),
      headlineMedium: title.copyWith(fontSize: 24),
      headlineSmall: title.copyWith(fontSize: 20),
      titleLarge: title.copyWith(fontSize: 20),
      titleMedium: title.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
      titleSmall: title.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
      bodyLarge: body.copyWith(fontSize: 16),
      bodyMedium: secondaryBody.copyWith(fontSize: 14),
      bodySmall: secondaryBody.copyWith(fontSize: 14),
      labelLarge: GoogleFonts.inter(
        color: text,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.4,
      ),
      labelMedium: GoogleFonts.inter(
        color: text,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.4,
      ),
      labelSmall: GoogleFonts.inter(
        color: secondary,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.4,
      ),
    );
  }
}

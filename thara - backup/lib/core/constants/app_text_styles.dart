import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

<<<<<<< HEAD
/// Centralized text style constants for the TharaGenix app.
=======
/// Centralized text style constants for the Thara Nutrition app.
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
/// All screens should use these instead of inline TextStyle / GoogleFonts calls.
class AppTextStyles {
  AppTextStyles._();

  static const Color _dark = Color(0xFF111827);
  static const Color _grey = Color(0xFF6B7280);

  // ── AppBar ───────────────────────────────────────────────────────────
  static TextStyle appBarTitle = GoogleFonts.inter(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: Colors.black,
  );

  // ── Headings ─────────────────────────────────────────────────────────
  static TextStyle heading = GoogleFonts.inter(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: _dark,
  );

  static TextStyle subheading = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: _dark,
  );

  // ── Body ─────────────────────────────────────────────────────────────
  static TextStyle body = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: _dark,
  );

  static TextStyle bodyMedium = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: _dark,
  );

  static TextStyle bodySemiBold = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: _dark,
  );

  // ── Small / Caption ──────────────────────────────────────────────────
  static TextStyle caption = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: _grey,
  );

  static TextStyle captionBold = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: _grey,
  );

  // ── Labels / Chips ───────────────────────────────────────────────────
  static TextStyle label = GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w600,
  );

  // ── Large numbers / stats ────────────────────────────────────────────
  static TextStyle stat = GoogleFonts.inter(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: _dark,
  );
}

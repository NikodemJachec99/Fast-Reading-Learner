import 'package:flutter/material.dart';

/// Tokens used by the Today prototype until the shared app theme is ready.
abstract final class TodayTheme {
  static const paper = Color(0xFFF7F5EE);
  static const ink = Color(0xFF163B34);
  static const muted = Color(0xFF55695F);
  static const border = Color(0xFFDCE3DD);
  static const surface = Colors.white;
  static const darkPaper = Color(0xFF0F2420);
  static const darkText = Color(0xFFE8F1EC);
  static const darkMuted = Color(0xFF9DB5AB);
  static const darkBorder = Color(0xFF24564C);
  static const hero = Color(0xFF163B34);
  static const heroTint = Color(0xFF24564C);
  static const heroText = Color(0xFFCFE6DB);
  static const action = Color(0xFF106350);
  static const streak = Color(0xFFB36B12);

  static const gutter = 22.0;
  static const gap = 12.0;
  static const cardRadius = 20.0;
  static const heroRadius = 26.0;
  static const tapSize = 44.0;
  static const actionHeight = 54.0;

  static const brand = TextStyle(fontSize: 18, fontWeight: FontWeight.w800);
  static const title = TextStyle(
    fontSize: 31,
    height: 1.08,
    fontWeight: FontWeight.w800,
  );
  static const planTitle = TextStyle(fontSize: 27, fontWeight: FontWeight.w800);
  static const body = TextStyle(fontSize: 15, fontWeight: FontWeight.w500);
  static const caption = TextStyle(fontSize: 12, fontWeight: FontWeight.w700);
  static const label = TextStyle(
    fontSize: 11,
    letterSpacing: 1,
    fontWeight: FontWeight.w800,
  );
  static const stat = TextStyle(fontSize: 25, fontWeight: FontWeight.w800);

  static const reading = (Color(0xFFDCF0E5), action);
  static const comprehension = (Color(0xFFFCECE6), Color(0xFF974E3D));
  static const memory = (Color(0xFFEDE8FA), Color(0xFF5B4691));
}

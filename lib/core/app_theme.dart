import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const stadium = Color(0xFF142A23);
const volt = Color(0xFFC9F36B);
const grass = Color(0xFF34745D);
const chalk = Color(0xFFF4F5EF);
const mist = Color(0xFFE4E8DF);
const muted = Color(0xFF52645A);
const paper = Color(0xFFFCFDF9);
const stadiumSystemBars = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: chalk,
  systemNavigationBarIconBrightness: Brightness.dark,
);

const displayFont = 'Barlow Condensed';
const bodyFont = 'Plus Jakarta Sans';

abstract final class Space {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
}

const editorialLabel = TextStyle(
  fontSize: 11,
  height: 1.3,
  fontWeight: FontWeight.w700,
  letterSpacing: 1.35,
);

TextStyle displayType(double size, Color color) => TextStyle(
  fontFamily: displayFont,
  color: color,
  fontSize: size,
  height: 1,
  fontWeight: FontWeight.w800,
);

final futGolTheme = _buildTheme();

ThemeData _buildTheme() => ThemeData(
  useMaterial3: true,
  fontFamily: bodyFont,
  colorScheme: ColorScheme.fromSeed(seedColor: grass, surface: chalk).copyWith(
    primary: grass,
    onPrimary: Colors.white,
    onSurface: stadium,
    onSurfaceVariant: muted,
    outlineVariant: mist,
  ),
  scaffoldBackgroundColor: chalk,
  textTheme: const TextTheme(
    bodyMedium: TextStyle(fontSize: 14, height: 1.4),
    bodySmall: TextStyle(fontSize: 12, height: 1.35),
    labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: stadium,
      foregroundColor: volt,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      minimumSize: const Size(48, 48),
    ),
  ),
  datePickerTheme: DatePickerThemeData(
    backgroundColor: chalk,
    headerBackgroundColor: stadium,
    headerForegroundColor: volt,
    headerHeadlineStyle: displayType(34, volt),
    headerHelpStyle: editorialLabel.copyWith(color: chalk),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(18)),
    ),
    surfaceTintColor: Colors.transparent,
    dayForegroundColor: _calendarInk,
    yearForegroundColor: _calendarInk,
    dayBackgroundColor: _calendarSelection,
    yearBackgroundColor: _calendarSelection,
    todayForegroundColor: const WidgetStatePropertyAll(stadium),
    todayBackgroundColor: _calendarSelection,
    todayBorder: const BorderSide(color: grass, width: 1.5),
    cancelButtonStyle: TextButton.styleFrom(foregroundColor: stadium),
    confirmButtonStyle: TextButton.styleFrom(foregroundColor: stadium),
  ),
);

final _calendarInk = WidgetStateProperty.resolveWith<Color?>((states) {
  if (states.contains(WidgetState.disabled)) return const Color(0xFF7D8981);
  return stadium;
});

final _calendarSelection = WidgetStateProperty.resolveWith<Color?>(
  (states) => states.contains(WidgetState.selected) ? volt : null,
);

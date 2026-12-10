import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const forest = Color(0xFF142A23);
const sage = Color(0xFF9FBEA3);
const field = Color(0xFFD4DFB2);
const ivory = Color(0xFFF5F3EB);
const mist = Color(0xFFDFE5DC);
const brass = Color(0xFFB79764);
const foliage = Color(0xFF365C48);
const muted = Color(0xFF536157);
const paper = Color(0xFFFCFBF6);
const heritageSystemBars = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarColor: ivory,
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
  height: 1.35,
  fontWeight: FontWeight.w700,
  letterSpacing: 1.1,
);

TextStyle heading(double size, Color color) => TextStyle(
  fontFamily: bodyFont,
  color: color,
  fontSize: size,
  height: 1.2,
  fontWeight: FontWeight.w700,
);

TextStyle scoreType(double size, Color color) => TextStyle(
  fontFamily: displayFont,
  color: color,
  fontSize: size,
  height: 1,
  fontWeight: FontWeight.w700,
);

final futGolTheme = ThemeData(
  useMaterial3: true,
  fontFamily: bodyFont,
  colorScheme: ColorScheme.fromSeed(seedColor: foliage, surface: ivory)
      .copyWith(
        primary: forest,
        onPrimary: ivory,
        onSurface: forest,
        onSurfaceVariant: muted,
        outlineVariant: mist,
      ),
  scaffoldBackgroundColor: ivory,
  textTheme: const TextTheme(
    bodyMedium: TextStyle(fontSize: 14, height: 1.4),
    bodySmall: TextStyle(fontSize: 12, height: 1.35),
    labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: sage,
      foregroundColor: forest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(7)),
      ),
      minimumSize: const Size(48, 48),
    ),
  ),
  datePickerTheme: DatePickerThemeData(
    backgroundColor: ivory,
    headerBackgroundColor: forest,
    headerForegroundColor: ivory,
    headerHeadlineStyle: heading(27, ivory),
    headerHelpStyle: editorialLabel.copyWith(color: sage),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(14)),
    ),
    surfaceTintColor: Colors.transparent,
    dayForegroundColor: _calendarInk,
    yearForegroundColor: _calendarInk,
    dayBackgroundColor: _calendarSelection,
    yearBackgroundColor: _calendarSelection,
    todayForegroundColor: const WidgetStatePropertyAll(forest),
    todayBackgroundColor: _calendarSelection,
    todayBorder: const BorderSide(color: foliage, width: 1.5),
    cancelButtonStyle: TextButton.styleFrom(foregroundColor: forest),
    confirmButtonStyle: TextButton.styleFrom(foregroundColor: forest),
  ),
);

final _calendarInk = WidgetStateProperty.resolveWith<Color?>((states) {
  if (states.contains(WidgetState.disabled)) return const Color(0xFF778277);
  return forest;
});

final _calendarSelection = WidgetStateProperty.resolveWith<Color?>(
  (states) => states.contains(WidgetState.selected) ? sage : null,
);

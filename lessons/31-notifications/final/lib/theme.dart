import 'package:flutter/material.dart';

/// HabitDaily's brand color: every other color is derived from it.
const seedColor = Color(0xFF2A9D8F);

ThemeData buildTheme(Brightness brightness) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: seedColor,
    brightness: brightness,
  );
  return ThemeData(
    colorScheme: colorScheme,
    appBarTheme: AppBarTheme(backgroundColor: colorScheme.surface),
    listTileTheme: ListTileThemeData(iconColor: colorScheme.primary),
    chipTheme: ChipThemeData(selectedColor: colorScheme.primaryContainer),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.onPrimary,
    ),
  );
}

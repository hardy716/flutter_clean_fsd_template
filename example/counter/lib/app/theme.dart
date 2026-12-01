import 'package:material_ui/material_ui.dart';

/// Light and dark Material 3 themes, seeded from one colour.
///
/// Lives in `app/` because a theme is composition, not a feature concern: no
/// feature may reach for it, and every page receives it through `MaterialApp`.
abstract final class AppTheme {
  static final ElevatedButtonThemeData _elevatedButtonTheme =
      ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );

  static const AppBarTheme _appBarTheme = AppBarTheme(
    centerTitle: true,
    elevation: 2,
  );

  static ThemeData get light => ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
    useMaterial3: true,
    appBarTheme: _appBarTheme,
    elevatedButtonTheme: _elevatedButtonTheme,
  );

  static ThemeData get dark => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.deepPurple,
      brightness: Brightness.dark,
    ),
    useMaterial3: true,
    appBarTheme: _appBarTheme,
    elevatedButtonTheme: _elevatedButtonTheme,
  );
}

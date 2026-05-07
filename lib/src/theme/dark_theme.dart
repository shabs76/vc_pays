import 'package:flutter/material.dart';

class WallsDarkColors {
  static const wallsOrage = Color(0xFFFE6D01);
  static const wallsGreen = Color(0xFF02C70D);
  static const wallsLightGreen = Color(0xFFC2EDBE);
  static const onSurface = Color(0xFFF3F3F3);
  static const wallsLightOrange = Color(0xFFF7EEE4);
  static const wallsContainer = Colors.black;
  static const inputsFill = Color.fromARGB(255, 85, 84, 94);
  static const hint = Color(0xAAE3E3E3);
  static const wallsSurface = Color(0xFF1A1925);
  static const Color errorText = Color(0xFFF1446D);
  static const Color errorSurface = Color(0xFFF9CED8);
  static const Color wallsLightGreyone = Color(0xFF8A9099);
  static const wallsShadow = Color.fromARGB(100, 123, 132, 127);
}

ThemeData darkTheme = ThemeData(
  useMaterial3: true,
  fontFamily: "lato",

  // -------------------- input decoration ------------------- //

  inputDecorationTheme: InputDecorationTheme(
    fillColor: WallsDarkColors.inputsFill,
    filled: true,
    isDense: true,
    prefixIconColor: WallsDarkColors.onSurface,
    prefixIconConstraints: BoxConstraints(minWidth: 28, maxWidth: 35),
    suffixIconConstraints: BoxConstraints(minWidth: 28, maxWidth: 35),
    contentPadding: EdgeInsets.symmetric(
      horizontal: 15,
      vertical: 6,
    ),
    hintStyle: TextStyle(
      color: WallsDarkColors.hint,
      fontSize: 13,
      fontWeight: FontWeight.w400,
    ),
    errorStyle: TextStyle(
      fontSize: 12.0,
      height: 0.8,
      color: WallsDarkColors.errorText,
    ),
    errorMaxLines: 1,
    errorBorder: OutlineInputBorder(
      borderSide: BorderSide(
        color: WallsDarkColors.errorText,
      ),
      gapPadding: 0,
      borderRadius: BorderRadius.circular(8),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: BorderSide(
        color: WallsDarkColors.wallsGreen,
      ),
      gapPadding: 0,
      borderRadius: BorderRadius.circular(8),
    ),
    enabledBorder: OutlineInputBorder(
      borderSide: const BorderSide(
        color: Colors.transparent,
      ),
      gapPadding: 0,
      borderRadius: BorderRadius.circular(8),
    ),
    border: OutlineInputBorder(
      borderSide: const BorderSide(
        color: WallsDarkColors.onSurface,
      ),
      gapPadding: 0,
      borderRadius: BorderRadius.circular(8),
    ),
  ),
  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,

  // ------------- appbar --------------------//

  appBarTheme: AppBarTheme(
    backgroundColor: WallsDarkColors.wallsSurface,
    elevation: 0,
    surfaceTintColor: Colors.transparent,
    shadowColor: Colors.transparent,
    centerTitle: true,
    titleTextStyle: TextStyle(
      fontSize: 17,
      color: WallsDarkColors.onSurface,
      fontWeight: FontWeight.w500,
    ),
  ),

  // -------------------- dialog --------------------//
  dialogTheme: DialogThemeData(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15),
    ),
    backgroundColor: WallsDarkColors.wallsSurface,
    elevation: 1,
  ),
  // ---------------------- cardtheme -----------------------//

  cardTheme: CardThemeData(
    shadowColor: WallsDarkColors.wallsShadow,
    clipBehavior: Clip.hardEdge,
    elevation: 0.5,
    color: WallsDarkColors.wallsContainer,
    margin: const EdgeInsets.only(bottom: 10),
    shape: Border.all(width: 0),
  ),

  // ------------------------- elevated button --------------------//

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
      ),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      backgroundColor: WallsDarkColors.wallsGreen,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      iconColor: Colors.white,
    ),
  ),

  // ---------------------------- outlined button -------------------//

  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
        side: BorderSide(color: WallsDarkColors.wallsGreen),
      ),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      backgroundColor: Colors.transparent,
      foregroundColor: WallsDarkColors.wallsGreen,
      iconColor: WallsDarkColors.wallsGreen,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
  ),

  // ---------------------------- text button -------------------//
  textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
    foregroundColor: WallsDarkColors.wallsGreen,
    textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
    padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 3),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  )),

  // ----------------------------- Color Scheme ------------------------ //
  colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: WallsDarkColors.wallsGreen,
      onPrimary: Colors.white,
      secondary: WallsDarkColors.wallsLightGreen,
      onSecondary: WallsDarkColors.onSurface,
      error: WallsDarkColors.errorSurface,
      onError: WallsDarkColors.errorText,
      surface: WallsDarkColors.wallsSurface,
      onSurface: WallsDarkColors.onSurface,
      surfaceContainer: WallsDarkColors.wallsContainer,
      surfaceContainerHighest: WallsDarkColors.inputsFill,
      outlineVariant: WallsDarkColors.wallsLightGreyone,
      shadow: WallsDarkColors.wallsShadow,
      outline: Color.fromARGB(255, 46, 163, 52),
      tertiary: WallsDarkColors.wallsOrage,
      onTertiary: Colors.white,
      tertiaryContainer: WallsDarkColors.wallsLightOrange),
  // ----------------------- text Theme -------------------------------- //
  textTheme: TextTheme(
    displayLarge: TextStyle(
      fontSize: 57,
      fontWeight: FontWeight.w500,
      color: WallsDarkColors.onSurface,
    ),
    displayMedium: TextStyle(
      fontSize: 45,
      fontWeight: FontWeight.w400,
      color: WallsDarkColors.onSurface,
    ),
    displaySmall: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w300,
      color: WallsDarkColors.onSurface,
    ),
    // headlines
    headlineLarge: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w500,
      color: WallsDarkColors.onSurface,
    ),
    headlineMedium: TextStyle(
      fontSize: 26,
      fontWeight: FontWeight.w400,
      color: WallsDarkColors.onSurface,
    ),
    headlineSmall: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w400,
      color: WallsDarkColors.onSurface,
    ),
    // title
    titleLarge: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: WallsDarkColors.onSurface,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: WallsDarkColors.onSurface,
    ),
    titleSmall: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: WallsDarkColors.onSurface,
    ),
    // body
    bodyLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      color: WallsDarkColors.onSurface,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: WallsDarkColors.onSurface,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: WallsDarkColors.onSurface,
    ),
  ),
);

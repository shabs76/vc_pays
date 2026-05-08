import 'package:flutter/material.dart';

class WallsLightColors {
  static const wallsOrage = Color(0xFFFE6D01);
  static const wallsGreen = Color(0xFF2b3dff);
  static const wallsLightGreen = Color.fromARGB(255, 95, 107, 247);
  static const onSurface = Color(0xFF1A120C);
  static const wallsLightOrange = Color(0xFFF7EEE4);
  static const wallsContainer = Colors.white;
  static const wallsSurface = Color(0xFFF2F2F7);
  static const inputsFill = Color(0xFFF0F9F0);
  static const hint = Color(0xAA1A120C);
  static const errorText = Color(0xFFF1446D);
  static const errorSurface = Color(0xFFF9CED8);
  static const wallsLightGreyone = Color(0xFF8A9099);
  static const wallsShadow = Color.fromARGB(100, 123, 132, 127);
}

ThemeData lightTheme = ThemeData(
  useMaterial3: true,
  fontFamily: "lato",

  // -------------------- input decoration ------------------- //

  inputDecorationTheme: InputDecorationTheme(
    fillColor: WallsLightColors.inputsFill,
    filled: true,
    isDense: true,
    prefixIconColor: WallsLightColors.onSurface,
    prefixIconConstraints: BoxConstraints(minWidth: 28, maxWidth: 35),
    suffixIconConstraints: BoxConstraints(minWidth: 28, maxWidth: 35),
    contentPadding: EdgeInsets.symmetric(
      horizontal: 15,
      vertical: 6,
    ),
    hintStyle: TextStyle(
        color: WallsLightColors.hint,
        fontSize: 13,
        fontWeight: FontWeight.w300),
    errorStyle: TextStyle(
      fontSize: 12.0,
      height: 0.8,
      color: WallsLightColors.errorText,
    ),
    errorMaxLines: 1,
    errorBorder: OutlineInputBorder(
      borderSide: BorderSide(
        color: WallsLightColors.errorText,
      ),
      gapPadding: 0,
      borderRadius: BorderRadius.circular(8),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: BorderSide(
        color: WallsLightColors.wallsGreen,
      ),
      gapPadding: 0,
      borderRadius: BorderRadius.circular(8),
    ),
    enabledBorder: OutlineInputBorder(
      borderSide: const BorderSide(
        color: WallsLightColors.onSurface,
      ),
      gapPadding: 0,
      borderRadius: BorderRadius.circular(8),
    ),
    border: OutlineInputBorder(
      borderSide: const BorderSide(
        color: Colors.transparent,
      ),
      gapPadding: 0,
      borderRadius: BorderRadius.circular(8),
    ),
  ),
  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,

  // ------------- appbar --------------------//

  appBarTheme: AppBarTheme(
    backgroundColor: WallsLightColors.wallsContainer,
    elevation: 0,
    surfaceTintColor: Colors.transparent,
    shadowColor: Colors.transparent,
    centerTitle: true,
    titleTextStyle: TextStyle(
      fontSize: 17,
      color: WallsLightColors.onSurface,
      fontWeight: FontWeight.w500,
    ),
  ),

  // -------------------- dialog --------------------//
  dialogTheme: DialogThemeData(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15),
    ),
    backgroundColor: Colors.white,
    elevation: 1,
  ),
  // ---------------------- cardtheme -----------------------//

  cardTheme: CardThemeData(
    shadowColor: WallsLightColors.wallsShadow,
    clipBehavior: Clip.hardEdge,
    elevation: 0.5,
    color: WallsLightColors.wallsContainer,
    margin: const EdgeInsets.only(bottom: 10),
    shape: Border.all(width: 0),
  ),

  // ------------------------- elevated button --------------------//

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
      ),
      iconSize: 20,
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      backgroundColor: WallsLightColors.wallsGreen,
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
        side: BorderSide(color: WallsLightColors.wallsGreen),
      ),
      iconSize: 20,
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      backgroundColor: Colors.transparent,
      foregroundColor: WallsLightColors.wallsGreen,
      iconColor: WallsLightColors.wallsGreen,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
  ),

  // ---------------------------- text button -------------------//
  textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
    iconSize: 20,
    iconColor: WallsLightColors.wallsGreen,
    foregroundColor: WallsLightColors.wallsGreen,
    textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
    padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 3),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  )),

  // ----------------------------- Color Scheme ------------------------ //
  colorScheme: const ColorScheme(
    brightness: Brightness.light,
    primary: WallsLightColors.wallsGreen,
    onPrimary: Colors.white,
    secondary: WallsLightColors.wallsLightGreen,
    onSecondary: WallsLightColors.onSurface,
    error: WallsLightColors.errorSurface,
    onError: WallsLightColors.errorText,
    surface: WallsLightColors.wallsSurface,
    onSurface: WallsLightColors.onSurface,
    surfaceContainer: WallsLightColors.wallsContainer,
    surfaceContainerHighest: WallsLightColors.inputsFill,
    outlineVariant: WallsLightColors.wallsLightGreyone,
    shadow: WallsLightColors.wallsShadow,
    outline: WallsLightColors.wallsGreen,
    tertiary: WallsLightColors.wallsOrage,
    onTertiary: Colors.white,
    tertiaryContainer: WallsLightColors.wallsLightOrange,
  ),
  // ----------------------- text Theme -------------------------------- //
  textTheme: TextTheme(
    displayLarge: TextStyle(
      fontSize: 57,
      fontWeight: FontWeight.w500,
      color: WallsLightColors.onSurface,
    ),
    displayMedium: TextStyle(
      fontSize: 45,
      fontWeight: FontWeight.w400,
      color: WallsLightColors.onSurface,
    ),
    displaySmall: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w300,
      color: WallsLightColors.onSurface,
    ),
    // headlines
    headlineLarge: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w500,
      color: WallsLightColors.onSurface,
    ),
    headlineMedium: TextStyle(
      fontSize: 26,
      fontWeight: FontWeight.w400,
      color: WallsLightColors.onSurface,
    ),
    headlineSmall: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w400,
      color: WallsLightColors.onSurface,
    ),
    // title
    titleLarge: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: WallsLightColors.onSurface,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: WallsLightColors.onSurface,
    ),
    titleSmall: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: WallsLightColors.onSurface,
    ),
    // body
    bodyLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      color: WallsLightColors.onSurface,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: WallsLightColors.onSurface,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w300,
      color: WallsLightColors.onSurface,
    ),
  ),
);

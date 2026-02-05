import 'package:flutter/material.dart';

class MiTema {
  // PALETA DE COLORES:
  static Color verde = const Color(0xff8B6F47);
  static Color crema = const Color(0xffFAF3E0);
  static Color cafeOscuro = const Color(0xff3E2723);
  static Color naranjaAmbar = const Color(0xffD97706);
  static Color coralSuave = const Color(0xffDC4C3E);
  static Color dorado = const Color(0xffC49A3C);
  static Color terracota = const Color(0xffB85C38);
  static Color beigeGris = const Color(0xffA89F91);

  static ThemeData temaApp(BuildContext context) {
    return ThemeData(
      colorScheme: _esquemaColores(context),
      appBarTheme: _temaAppBar(),
      snackBarTheme: _temaSnack(),
    );
  }

  static ColorScheme _esquemaColores(BuildContext context) {
    return ColorScheme(
      brightness: MediaQuery.platformBrightnessOf(context),
      primary: verde,
      onPrimary: crema,
      secondary: terracota,
      onSecondary: beigeGris,
      error: coralSuave,
      onError: crema,
      surface: crema,
      onSurface: cafeOscuro,
    );
  }

  static AppBarTheme _temaAppBar() {
    return AppBarTheme(backgroundColor: verde, foregroundColor: crema);
  }

  static SnackBarThemeData _temaSnack() {
    return SnackBarThemeData(
      backgroundColor: cafeOscuro,
      contentTextStyle: TextStyle(color: crema, fontSize: 18),
    );
  }
}

import 'package:flutter/material.dart';

class AppColors {
  static const green = Color(0xFF0E8A2B);
  static const lightGreen = Color(0xFF45B85A);
  static const darkGreen = Color(0xFF0B5A1F);
  static const blue = Color(0xFF0A3D91);
  static const ink = Color(0xFF101828);
  static const muted = Color(0xFF475467);
}

class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.green,
          primary: AppColors.green,
        ),
        scaffoldBackgroundColor: Colors.white,
      );
}

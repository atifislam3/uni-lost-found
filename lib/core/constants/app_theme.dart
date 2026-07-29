import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  static final ThemeData lightTheme = ThemeData(
    primaryColor: AppColors.primary,
    useMaterial3: true,
  );
  
  static final ThemeData darkTheme = ThemeData(
    primaryColor: AppColors.primary,
    useMaterial3: true,
    brightness: Brightness.dark,
  );
}

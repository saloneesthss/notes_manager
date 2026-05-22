import 'package:flutter/material.dart';

class AppColors {
  static const Color background = Color(0xffFFF6FA);
  static const Color appbar = Color(0xffFFF6FA);
  static const Color text = Color(0xff191519);
  static const Color grey = Color(0xff808080);
  // static const Color pink = Color(0xffD81B60);
  static const Color cards = Color(0xffe7e7e8);
  static const Color accent = Color(0xff37474f);
  static const Color red = Color(0xffb33c3c);
}

class AppThemes {
  static ThemeData get theme {
    return ThemeData(
      scaffoldBackgroundColor: AppColors.background,
      useMaterial3: true,
    );
  }
}
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const royalBlue = Color(0xFF1E9C2F);
  static const royalBlueDark = Color(0xFF0F6B22);
  static const skyBlue = Color(0xFFE4F4E2);
  static const green = Color(0xFF2EAD3A);
  static const greenLight = Color(0xFFEAF7E8);

  static const background = Color(0xFFF7FAF5);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceSoft = Color(0xFFEEF4EB);
  static const border = Color(0xFFDDE8DA);

  static const textPrimary = Color(0xFF14261A);
  static const textSecondary = Color(0xFF6B7C70);

  static const copper = Color(0xFFF2A20C);
  static const copperLight = Color(0xFFFFF3D6);
  static const success = Color(0xFF1E9C2F);
  static const warning = Color(0xFFE18A24);
  static const error = Color(0xFFD64545);

  static const splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFEAF7E8), Colors.white],
  );

  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0F6B22), Color(0xFF2EAD3A)],
  );
}

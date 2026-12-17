import 'package:flutter/material.dart';

class AppSize {
  AppSize._();

  static bool _isInitialized = false; // Initialization flag

  static late double statusBarHeight; // Safe area top inset
  static late double bottomInset; // Safe area bottom inset
  static late double screenWidth; // Device width
  static late double screenHeight; // Device height

  // Responsive safe area bottom inset
  static double get responsiveBottomInset =>
      bottomInset == 0.0 ? 16.0 : bottomInset;

  // Initialize
  static void init(BuildContext context) async {
    if (_isInitialized) return;
    statusBarHeight = MediaQuery.paddingOf(context).top;
    bottomInset = MediaQuery.paddingOf(context).bottom;
    screenWidth = MediaQuery.sizeOf(context).width;
    screenHeight = MediaQuery.sizeOf(context).height;
    _isInitialized = true;
  }
}

import 'package:flutter/material.dart';

class ThemeController extends ChangeNotifier {
  // Default values
  Color _primaryColor = const Color(0xFF1A237E); // Indigo
  Color _accentColor = const Color(0xFF00BFA5);  // Teal

  Color get primaryColor => _primaryColor;
  Color get accentColor => _accentColor;

  // Method to toggle between Indigo and Teal themes
  void toggleTheme(bool isTeal) {
    if (isTeal) {
      _primaryColor = const Color(0xFF00695C); // Deep Teal
      _accentColor = const Color(0xFF4DB6AC);  // Light Teal
    } else {
      _primaryColor = const Color(0xFF1A237E); // Indigo
      _accentColor = const Color(0xFF5C6BC0);  // Light Indigo
    }
    notifyListeners();
  }
}

// Global instance for easy access
final themeController = ThemeController();
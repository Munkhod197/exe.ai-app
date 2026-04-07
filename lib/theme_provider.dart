import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider with ChangeNotifier {
  // Анхны утгууд
  Color _accentColor = Colors.purpleAccent;
  String _selectedColorName = "Purple Neon";

  // Getter-үүд
  Color get accentColor => _accentColor;
  String get selectedColorName => _selectedColorName;

  ThemeProvider() {
    _loadTheme();
  }

  void setAccentColor(Color color, String name) async {
    _accentColor = color;
    _selectedColorName = name;
    
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme_color_name', name);
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final savedName = prefs.getString('theme_color_name') ?? "Purple Neon";
    
    _selectedColorName = savedName;
    _accentColor = _getColorFromName(savedName);
    
    notifyListeners();
  }

  Color _getColorFromName(String name) {
    switch (name) {
      case "Cyan Glitch": return Colors.cyanAccent;
      case "Pink Cyber": return Colors.pinkAccent;
      case "Green Matrix": return Colors.greenAccent;
      case "Amber Retro": return Colors.orangeAccent;
      case "Purple Neon":
      default:
        return Colors.purpleAccent;
    }
  }
}
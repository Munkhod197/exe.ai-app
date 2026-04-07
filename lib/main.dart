import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'language_provider.dart';
import 'theme_provider.dart'; 
import 'screens/login_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const ExeAIApp(),
    ),
  );
}

class ExeAIApp extends StatelessWidget {
  const ExeAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EXE.AI',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF030306),
        
        primaryColor: themeProvider.accentColor,
        
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: themeProvider.accentColor, 
          selectionColor: themeProvider.accentColor.withOpacity(0.3), 
          selectionHandleColor: themeProvider.accentColor, 
        ),

        colorScheme: ColorScheme.dark(
          primary: themeProvider.accentColor,
          secondary: themeProvider.accentColor,
          surface: const Color(0xFF0D0B14),
        ),
        
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: themeProvider.accentColor.withOpacity(0.1),
            foregroundColor: themeProvider.accentColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),

        inputDecorationTheme: InputDecorationTheme(
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: themeProvider.accentColor, width: 2),
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      home: const LoginScreen(),
    );
  }
}
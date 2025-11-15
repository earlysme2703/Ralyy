import 'package:flutter/material.dart';

class AppConstants {
  // App Info
  static const String appName = 'Daalyy Gallery';
  static const String appTagline = 'Our Journey Stories';
  
  // Supabase Configuration
  // GANTI dengan credentials Anda!
  static const String supabaseUrl = 'https://mpkvqiqujflzeicxqgty.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im1wa3ZxaXF1amZsemVpY3hxZ3R5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjMxODY0MDksImV4cCI6MjA3ODc2MjQwOX0.UkE_SkCp7Y937YPavHIqBSgQU6qPkz_Nrn8eRZ9kENA';
  // Storage
  static const String storageBucket = 'diary-images';
  static const int maxImageSizeBytes = 5 * 1024 * 1024; // 5MB
  static const int imageQuality = 85; // 0-100
  static const int maxImageWidth = 1080;
  
  // Database Tables
  static const String tableProfiles = 'profiles';
  static const String tableDiaryEntries = 'diary_entries';
  
  // Colors
  static const Color user1Color = Color(0xFFFF6B6B); // Red/Pink
  static const Color user2Color = Color(0xFF4ECDC4); // Teal/Cyan
  static const Color primaryColor = Color(0xFF6C5CE7); // Purple
  static const Color backgroundColor = Color(0xFFF8F9FA);
  static const Color cardColor = Colors.white;
  static const Color textPrimary = Color(0xFF2D3436);
  static const Color textSecondary = Color(0xFF636E72);
  
  // Spacing
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double borderRadius = 12.0;
  
  // Animation
  static const Duration animationDuration = Duration(milliseconds: 300);
  
  // Shared Preferences Keys
  static const String keyThemeMode = 'theme_mode';
  static const String keyUserProfile = 'user_profile';
}

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppConstants.primaryColor,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: AppConstants.backgroundColor,
    appBarTheme: const AppBarTheme(
      elevation: 0,
      centerTitle: true,
      backgroundColor: Colors.white,
      foregroundColor: AppConstants.textPrimary,
    ),
    cardTheme: CardTheme(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
      ),
      color: AppConstants.cardColor,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        borderSide: const BorderSide(color: AppConstants.primaryColor, width: 2),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        ),
      ),
    ),
  );
  
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppConstants.primaryColor,
      brightness: Brightness.dark,
    ),
  );
}
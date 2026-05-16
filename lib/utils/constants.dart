import 'package:flutter/material.dart';

class AppConstants {
  static const String appName = 'Mini School Management';

  // Production backend URL
  // You can override during deployment:
  // flutter build web --dart-define=API_BASE_URL=https://your-api.onrender.com/api

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://mini-school-backend.onrender.com/api',
  );

  static const List<String> locations = [
    'All Locations',
    'Hyderabad',
    'Pune',
    'Chennai',
    'Delhi',
    'Jaipur',
  ];

  static const List<String> boards = [
    'All Boards',
    'CBSE',
    'ICSE',
    'State',
  ];
}

class AppColors {
  static const Color primary = Color(0xFF1565C0);
  static const Color primaryDark = Color(0xFF0D47A1);
  static const Color background = Color(0xFFF4F8FC);
  static const Color surface = Colors.white;
  static const Color textPrimary = Color(0xFF102033);
  static const Color textMuted = Color(0xFF667085);
  static const Color border = Color(0xFFD9E4F2);
}

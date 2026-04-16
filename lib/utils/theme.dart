import 'package:flutter/material.dart';

// ─── Color Palette ──────────────────────────────────────────────────────────

const kBg        = Color(0xFF0E1117);
const kSurface   = Color(0xFF161B27);
const kCard      = Color(0xFF1C2130);
const kBorder    = Color(0xFF2A2D3A);
const kAccent    = Color(0xFF6C63FF);
const kAccent2   = Color(0xFFA78BFA);
const kGreen     = Color(0xFF34D399);
const kRed       = Color(0xFFF87171);
const kAmber     = Color(0xFFFBBF24);
const kBlue      = Color(0xFF60A5FA);
const kText      = Color(0xFFDDE1ED);
const kTextMuted = Color(0xFF6B7280);
const kTextSub   = Color(0xFF9CA3AF);

// Medicine card colours (cycle by index)
const kMedColors = [
  Color(0xFFA78BFA), // purple
  Color(0xFF34D399), // green
  Color(0xFF60A5FA), // blue
  Color(0xFFFBBF24), // amber
  Color(0xFFF87171), // red
  Color(0xFF2DD4BF), // teal
  Color(0xFFF472B6), // pink
  Color(0xFF818CF8), // indigo
];

// Report types
const kReportTypes = [
  {'key': 'blood',  'label': 'Blood Test', 'emoji': '🩸', 'color': 0xFF2B1414},
  {'key': 'xray',   'label': 'X-Ray',      'emoji': '🫁', 'color': 0xFF1A2E4A},
  {'key': 'ecg',    'label': 'ECG',        'emoji': '❤️', 'color': 0xFF112B1E},
  {'key': 'mri',    'label': 'MRI / CT',   'emoji': '🧠', 'color': 0xFF1E1640},
  {'key': 'urine',  'label': 'Urine Test', 'emoji': '🧪', 'color': 0xFF2B2010},
  {'key': 'other',  'label': 'অন্যান্য', 'emoji': '📋', 'color': 0xFF1A1A2E},
];

String reportEmoji(String type) =>
  (kReportTypes.firstWhere((r) => r['key'] == type, orElse: () => kReportTypes.last)['emoji'] as String);

Color reportBgColor(String type) =>
  Color((kReportTypes.firstWhere((r) => r['key'] == type, orElse: () => kReportTypes.last)['color'] as int));

String reportLabel(String type) =>
  (kReportTypes.firstWhere((r) => r['key'] == type, orElse: () => kReportTypes.last)['label'] as String);

// Medicine forms
const kMedicineForms = ['Tablet', 'Capsule', 'Syrup', 'Injection', 'Drop', 'Inhaler', 'Cream', 'Other'];
const kDosageUnits   = ['mg', 'ml', 'mcg', 'g', 'IU'];
const kMealInstructions = ['Before meal', 'After meal', 'With meal', 'Any time'];

// ─── Theme ──────────────────────────────────────────────────────────────────

class AppTheme {
  static ThemeData get dark => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: kBg,
    colorScheme: const ColorScheme.dark(
      primary: kAccent,
      secondary: kAccent2,
      surface: kSurface,
      onSurface: kText,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: kBg,
      elevation: 0,
      titleTextStyle: TextStyle(color: kText, fontSize: 16, fontWeight: FontWeight.w600),
      iconTheme: IconThemeData(color: kTextSub),
    ),
    cardTheme: CardThemeData(
      color: kSurface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: kBorder, width: 1),
      ),
      margin: const EdgeInsets.only(bottom: 8),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: kCard,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: kBorder)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: kBorder)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: kAccent)),
      labelStyle: const TextStyle(color: kTextMuted, fontSize: 13),
      hintStyle: const TextStyle(color: kTextMuted, fontSize: 13),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: kAccent,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(vertical: 12),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: kAccent),
    ),
    dividerColor: kBorder,
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: kSurface,
      selectedItemColor: kAccent,
      unselectedItemColor: kTextMuted,
      elevation: 0,
      type: BottomNavigationBarType.fixed,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: kCard,
      labelStyle: const TextStyle(fontSize: 11, color: kTextSub),
      side: const BorderSide(color: kBorder),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
    ),
    textTheme: const TextTheme(
      titleLarge:  TextStyle(color: kText,     fontSize: 18, fontWeight: FontWeight.w600),
      titleMedium: TextStyle(color: kText,     fontSize: 15, fontWeight: FontWeight.w500),
      bodyMedium:  TextStyle(color: kText,     fontSize: 13),
      bodySmall:   TextStyle(color: kTextMuted,fontSize: 11),
      labelSmall:  TextStyle(color: kTextMuted,fontSize: 10),
    ),
  );
}

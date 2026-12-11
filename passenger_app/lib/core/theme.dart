import 'package:material_ui/material_ui.dart';
import 'constants.dart';

ThemeData buildKdtTheme() => ThemeData(
    useMaterial3: true,
    appBarTheme: const AppBarTheme(
        backgroundColor: burgundy, foregroundColor: Colors.white),
    scaffoldBackgroundColor: const Color(0xFFF5F5F5),
    colorScheme: ColorScheme.fromSeed(seedColor: burgundy, primary: burgundy),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
            backgroundColor: burgundy,
            foregroundColor: Colors.white,
            minimumSize: const Size(0, 50))),
    inputDecorationTheme:
        const InputDecorationTheme(border: OutlineInputBorder()));

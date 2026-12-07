import 'package:flutter/material.dart';

ThemeData temaNature(Brightness brilho) {
  final claro = brilho == Brightness.light;
  const semente = Color(0xFF6B3148);
  final fundo = claro ? const Color(0xFFF6F4F2) : const Color(0xFF121110);
  final cartao = claro ? Colors.white : const Color(0xFF1C1A1B);
  final titulo = claro ? const Color(0xFF1A1A1A) : const Color(0xFFF6F3F2);

  return ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: semente, brightness: brilho),
    useMaterial3: true,
    scaffoldBackgroundColor: fundo,
    appBarTheme: AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: fundo,
      foregroundColor: titulo,
      titleTextStyle: TextStyle(color: titulo, fontSize: 20, fontWeight: FontWeight.w600),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: cartao,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: cartao,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
    listTileTheme: const ListTileThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
    ),
  );
}

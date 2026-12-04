import 'package:flutter/material.dart';

import '../services/definicoes.dart';

class TemaEstado extends ChangeNotifier {
  TemaEstado._();

  static final instancia = TemaEstado._();

  ThemeMode modo = ThemeMode.light;

  Future<void> carregar() async {
    modo = _deTexto(await Definicoes.tema());
  }

  Future<void> definir(ThemeMode novo) async {
    modo = novo;
    await Definicoes.guardarTema(_paraTexto(novo));
    notifyListeners();
  }

  static ThemeMode _deTexto(String valor) {
    return switch (valor) {
      'escuro' => ThemeMode.dark,
      'sistema' => ThemeMode.system,
      _ => ThemeMode.light,
    };
  }

  static String _paraTexto(ThemeMode modo) {
    return switch (modo) {
      ThemeMode.dark => 'escuro',
      ThemeMode.system => 'sistema',
      ThemeMode.light => 'claro',
    };
  }
}

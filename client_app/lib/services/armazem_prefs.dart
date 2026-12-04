import 'package:shared_preferences/shared_preferences.dart';

class ArmazemDefinicoes {
  ArmazemDefinicoes._();

  static Future<String?> texto(String chave) async {
    final prefs = await SharedPreferences.getInstance();
    final valor = prefs.getString(chave);
    if (valor == null || valor.trim().isEmpty) return null;
    return valor.trim();
  }

  static Future<void> guardarTexto(String chave, String? valor) async {
    final prefs = await SharedPreferences.getInstance();
    if (valor == null || valor.trim().isEmpty) {
      await prefs.remove(chave);
    } else {
      await prefs.setString(chave, valor.trim());
    }
  }

  static Future<bool> booleano(String chave, {bool padrao = false}) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(chave) ?? padrao;
  }

  static Future<void> guardarBooleano(String chave, bool valor) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(chave, valor);
  }

  static Future<int> inteiro(String chave, {required int padrao}) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(chave) ?? padrao;
  }

  static Future<void> guardarInteiro(String chave, int valor) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(chave, valor);
  }
}

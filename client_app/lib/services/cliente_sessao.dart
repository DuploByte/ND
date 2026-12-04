import 'package:shared_preferences/shared_preferences.dart';

class ClienteSessao {
  static const _chave = 'cliente_token';

  static Future<String?> token() async {
    final prefs = await SharedPreferences.getInstance();
    final valor = prefs.getString(_chave);
    if (valor == null || valor.isEmpty) return null;
    return valor;
  }

  static Future<void> guardar(String? token) async {
    final prefs = await SharedPreferences.getInstance();
    if (token == null || token.isEmpty) {
      await prefs.remove(_chave);
    } else {
      await prefs.setString(_chave, token);
    }
  }
}

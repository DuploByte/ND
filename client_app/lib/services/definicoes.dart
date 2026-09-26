import 'package:shared_preferences/shared_preferences.dart';

class Definicoes {
  static const _chaveUrl = 'agenda_url';
  static const _chavePin = 'pin';
  static const _chaveServidor = 'servidor_ativo';
  static const _chaveToken = 'ngrok_token';

  static Future<String?> url() async {
    final prefs = await SharedPreferences.getInstance();
    final valor = prefs.getString(_chaveUrl);
    if (valor == null || valor.trim().isEmpty) return null;
    return valor.trim();
  }

  static Future<void> guardarUrl(String? url) async {
    final prefs = await SharedPreferences.getInstance();
    if (url == null || url.trim().isEmpty) {
      await prefs.remove(_chaveUrl);
    } else {
      await prefs.setString(_chaveUrl, url.trim());
    }
  }

  static Future<String?> pin() async {
    final prefs = await SharedPreferences.getInstance();
    final valor = prefs.getString(_chavePin);
    if (valor == null || valor.isEmpty) return null;
    return valor;
  }

  static Future<void> guardarPin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_chavePin, pin);
  }

  static Future<bool> servidorAtivo() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_chaveServidor) ?? false;
  }

  static Future<void> guardarServidorAtivo(bool ativo) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_chaveServidor, ativo);
  }

  static Future<String?> tokenNgrok() async {
    final prefs = await SharedPreferences.getInstance();
    final valor = prefs.getString(_chaveToken);
    if (valor == null || valor.trim().isEmpty) return null;
    return valor.trim();
  }

  static Future<void> guardarTokenNgrok(String? token) async {
    final prefs = await SharedPreferences.getInstance();
    if (token == null || token.trim().isEmpty) {
      await prefs.remove(_chaveToken);
    } else {
      await prefs.setString(_chaveToken, token.trim());
    }
  }
}

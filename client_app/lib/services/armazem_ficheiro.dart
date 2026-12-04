import 'dart:convert';
import 'dart:io';

import '../site/ambiente.dart';
import 'package:path/path.dart' as p;

import '../data/pasta_dados.dart' if (dart.library.ui) '../data/pasta_dados_app.dart';

class ArmazemDefinicoes {
  ArmazemDefinicoes._();

  static final Map<String, Object?> _memoria = {};
  static bool _lido = false;
  static String? _ficheiro;

  static Future<String> _caminho() async {
    if (_ficheiro != null) return _ficheiro!;
    if (AmbienteSite.ativo) {
      _ficheiro = AmbienteSite.ficheiroDefinicoes;
    } else {
      _ficheiro = p.join(await pastaDadosApp(), 'definicoes.json');
    }
    return _ficheiro!;
  }

  static Future<void> _garantir() async {
    if (_lido) return;
    final ficheiro = File(await _caminho());
    if (await ficheiro.exists()) {
      try {
        final dados = jsonDecode(await ficheiro.readAsString());
        if (dados is Map) {
          dados.forEach((chave, valor) {
            if (chave is String) _memoria[chave] = valor;
          });
        }
      } catch (_) {}
    }
    _lido = true;
  }

  static Future<void> _gravar() async {
    final caminho = await _caminho();
    final pasta = Directory(p.dirname(caminho));
    if (!await pasta.exists()) await pasta.create(recursive: true);
    await File(caminho).writeAsString(const JsonEncoder.withIndent('  ').convert(_memoria));
  }

  static Future<String?> texto(String chave) async {
    await _garantir();
    final valor = _memoria[chave];
    if (valor is! String || valor.trim().isEmpty) return null;
    return valor.trim();
  }

  static Future<void> guardarTexto(String chave, String? valor) async {
    await _garantir();
    if (valor == null || valor.trim().isEmpty) {
      _memoria.remove(chave);
    } else {
      _memoria[chave] = valor.trim();
    }
    await _gravar();
  }

  static Future<bool> booleano(String chave, {bool padrao = false}) async {
    await _garantir();
    final valor = _memoria[chave];
    if (valor is bool) return valor;
    return padrao;
  }

  static Future<void> guardarBooleano(String chave, bool valor) async {
    await _garantir();
    _memoria[chave] = valor;
    await _gravar();
  }

  static Future<int> inteiro(String chave, {required int padrao}) async {
    await _garantir();
    final valor = _memoria[chave];
    if (valor is int) return valor;
    if (valor is num) return valor.toInt();
    return padrao;
  }

  static Future<void> guardarInteiro(String chave, int valor) async {
    await _garantir();
    _memoria[chave] = valor;
    await _gravar();
  }
}

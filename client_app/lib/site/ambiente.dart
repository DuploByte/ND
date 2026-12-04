import 'dart:io';

/// Ambiente do site no servidor (VPS). Sem Flutter UI e sem ngrok.
class AmbienteSite {
  AmbienteSite._();

  static bool get ativo {
    final valor = Platform.environment['ND_SITE']?.trim().toLowerCase();
    if (valor == '1' || valor == 'true' || valor == 'sim') return true;
    return Platform.environment.containsKey('ND_DATA_DIR');
  }

  static String get pastaDados {
    final definida = Platform.environment['ND_DATA_DIR']?.trim();
    if (definida != null && definida.isNotEmpty) return definida;
    return Directory.current.path;
  }

  static String get ficheiroBase => '$pastaDados${Platform.pathSeparator}nd.db';

  static String get ficheiroDefinicoes =>
      '$pastaDados${Platform.pathSeparator}definicoes.json';

  static int get porta {
    final bruto = Platform.environment['PORT'] ?? Platform.environment['ND_PORT'];
    final porta = int.tryParse(bruto?.trim() ?? '');
    if (porta != null && porta > 0 && porta < 65536) return porta;
    return 8080;
  }

  static String? get urlPublica {
    final valor = Platform.environment['ND_URL']?.trim();
    if (valor == null || valor.isEmpty) return null;
    return valor.endsWith('/') ? valor.substring(0, valor.length - 1) : valor;
  }

  static String? get gestorNome => _texto('ND_GESTOR_NOME');
  static String? get gestorEmail => _texto('ND_GESTOR_EMAIL');
  static String? get gestorTelefone => _texto('ND_GESTOR_TELEFONE');
  static String? get gestorSenha => _texto('ND_GESTOR_SENHA');

  static String? _texto(String chave) {
    final valor = Platform.environment[chave]?.trim();
    if (valor == null || valor.isEmpty) return null;
    return valor;
  }
}

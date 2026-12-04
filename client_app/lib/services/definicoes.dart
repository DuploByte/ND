import 'armazem_definicoes.dart';

class Definicoes {
  static const _chaveUrl = 'agenda_url';
  static const _chavePin = 'pin';
  static const _chaveServidor = 'servidor_ativo';
  static const _chaveToken = 'ngrok_token';
  static const _chaveTema = 'tema';
  static const _chaveLembretes = 'lembretes_ativos';
  static const _chaveLembreteHoras = 'lembrete_horas';
  static const _chaveCorreioEmail = 'correio_email';
  static const _chaveCorreioSenha = 'correio_senha';
  static const _chaveCorreioServico = 'correio_servico';
  static const _chaveCorreioHost = 'correio_host';
  static const _chaveCorreioPorta = 'correio_porta';

  static Future<String?> url() => ArmazemDefinicoes.texto(_chaveUrl);

  static Future<void> guardarUrl(String? url) =>
      ArmazemDefinicoes.guardarTexto(_chaveUrl, url);

  static Future<String?> pin() => ArmazemDefinicoes.texto(_chavePin);

  static Future<void> guardarPin(String pin) =>
      ArmazemDefinicoes.guardarTexto(_chavePin, pin);

  static Future<bool> servidorAtivo() =>
      ArmazemDefinicoes.booleano(_chaveServidor);

  static Future<void> guardarServidorAtivo(bool ativo) =>
      ArmazemDefinicoes.guardarBooleano(_chaveServidor, ativo);

  static Future<String?> tokenNgrok() => ArmazemDefinicoes.texto(_chaveToken);

  static Future<void> guardarTokenNgrok(String? token) =>
      ArmazemDefinicoes.guardarTexto(_chaveToken, token);

  static Future<String> tema() async =>
      await ArmazemDefinicoes.texto(_chaveTema) ?? 'claro';

  static Future<void> guardarTema(String tema) =>
      ArmazemDefinicoes.guardarTexto(_chaveTema, tema);

  static Future<bool> lembretesAtivos() =>
      ArmazemDefinicoes.booleano(_chaveLembretes, padrao: true);

  static Future<int> lembreteHoras() async {
    final horas = await ArmazemDefinicoes.inteiro(_chaveLembreteHoras, padrao: 24);
    if (horas == 2 || horas == 12 || horas == 24) return horas;
    return 24;
  }

  static Future<String?> correioEmail() => ArmazemDefinicoes.texto(_chaveCorreioEmail);

  static Future<String?> correioSenha() => ArmazemDefinicoes.texto(_chaveCorreioSenha);

  static Future<String> correioServico() async =>
      await ArmazemDefinicoes.texto(_chaveCorreioServico) ?? 'gmail';

  static Future<String?> correioHost() => ArmazemDefinicoes.texto(_chaveCorreioHost);

  static Future<int> correioPorta() =>
      ArmazemDefinicoes.inteiro(_chaveCorreioPorta, padrao: 587);

  static Future<void> guardarLembretes({
    required bool ativos,
    required int horas,
    required String email,
    required String? senha,
    required String servico,
    required String host,
    required int porta,
  }) async {
    await ArmazemDefinicoes.guardarBooleano(_chaveLembretes, ativos);
    await ArmazemDefinicoes.guardarInteiro(_chaveLembreteHoras, horas);
    await ArmazemDefinicoes.guardarTexto(_chaveCorreioEmail, email);
    if (senha != null && senha.isNotEmpty) {
      await ArmazemDefinicoes.guardarTexto(_chaveCorreioSenha, senha);
    }
    await ArmazemDefinicoes.guardarTexto(_chaveCorreioServico, servico);
    await ArmazemDefinicoes.guardarTexto(_chaveCorreioHost, host);
    await ArmazemDefinicoes.guardarInteiro(_chaveCorreioPorta, porta);
  }
}

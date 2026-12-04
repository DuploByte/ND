import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

import 'definicoes.dart';

class ContaCorreio {
  const ContaCorreio({
    required this.ativa,
    required this.horas,
    required this.email,
    required this.senha,
    required this.servico,
    required this.host,
    required this.porta,
  });

  final bool ativa;
  final int horas;
  final String? email;
  final String? senha;
  final String servico;
  final String? host;
  final int porta;

  bool get pronta {
    if (!ativa || email == null || senha == null) return false;
    if (servico == 'outro' && (host == null || host!.isEmpty)) return false;
    return true;
  }

  String get servidor {
    return switch (servico) {
      'outlook' => 'smtp.office365.com',
      'outro' => host ?? '',
      _ => 'smtp.gmail.com',
    };
  }

  int get portaSmtp => servico == 'outro' ? porta : 587;

  static Future<ContaCorreio> ler() async {
    return ContaCorreio(
      ativa: await Definicoes.lembretesAtivos(),
      horas: await Definicoes.lembreteHoras(),
      email: await Definicoes.correioEmail(),
      senha: await Definicoes.correioSenha(),
      servico: await Definicoes.correioServico(),
      host: await Definicoes.correioHost(),
      porta: await Definicoes.correioPorta(),
    );
  }
}

Future<void> enviarEmailClinica({
  required ContaCorreio conta,
  required String destino,
  required String assunto,
  required String texto,
}) async {
  final origem = conta.email;
  final senha = conta.senha;
  if (origem == null || senha == null) {
    throw StateError('Falta o email da clínica.');
  }
  final smtp = SmtpServer(
    conta.servidor,
    port: conta.portaSmtp,
    username: origem,
    password: senha,
    ssl: conta.portaSmtp == 465,
  );
  final mensagem = Message()
    ..from = Address(origem, 'Nature Derme')
    ..recipients.add(destino)
    ..subject = assunto
    ..text = texto;
  await send(mensagem, smtp);
}

String erroDeEnvio(Object erro) {
  final texto = erro.toString();
  if (texto.contains('535') || texto.contains('Username and Password') || texto.contains('Authentication')) {
    return 'O email ou a palavra-passe da clínica não foram aceites.';
  }
  return 'Não consegui enviar o lembrete. Confirma o email da clínica nas definições.';
}

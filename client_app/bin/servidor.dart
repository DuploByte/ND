import 'dart:io';

import 'package:client_app/data/agenda_local.dart';
import 'package:client_app/data/preparar_base.dart';
import 'package:client_app/services/definicoes.dart';
import 'package:client_app/services/lembrete_automatico.dart';
import 'package:client_app/services/servidor_agenda.dart';
import 'package:client_app/site/ambiente.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Servidor do site Nature Derme (VPS). Sem janela Windows e sem ngrok.
///
/// Exemplo:
///   set ND_SITE=1
///   set ND_DATA_DIR=C:\dados\naturederme
///   flutter build web --release
///   dart run bin/servidor.dart
Future<void> main(List<String> args) async {
  if (!AmbienteSite.ativo) {
    stderr.writeln(
      'Define ND_SITE=1 (ou ND_DATA_DIR) para correr o site no servidor.\n'
      'Exemplo: ND_SITE=1 ND_DATA_DIR=./data dart run bin/servidor.dart',
    );
    exitCode = 64;
    return;
  }

  await initializeDateFormatting('pt_PT');
  await prepararBaseDeDados();

  final pasta = Directory(AmbienteSite.pastaDados);
  if (!await pasta.exists()) await pasta.create(recursive: true);

  await _aplicarCorreioDoAmbiente();

  final agenda = await AgendaLocal.abrir();
  await _criarGestorInicial(agenda);

  final lembretes = LembreteAutomatico();
  lembretes.ligar(agenda);

  final servidor = ServidorAgenda(agenda);
  servidor.internetLigada = () => true;
  await servidor.iniciar();

  final url = AmbienteSite.urlPublica;
  stdout.writeln('Nature Derme no ar em http://0.0.0.0:${servidor.porta}');
  stdout.writeln('Gestão: /admin · Clientes: /clientes');
  stdout.writeln('Dados: ${AmbienteSite.pastaDados}');
  if (url != null) stdout.writeln('Domínio: $url');
  stdout.writeln('Ctrl+C para parar.');

  await ProcessSignal.sigint.watch().first;
  lembretes.parar();
  await servidor.parar();
}

Future<void> _aplicarCorreioDoAmbiente() async {
  final email = Platform.environment['ND_SMTP_EMAIL']?.trim();
  final senha = Platform.environment['ND_SMTP_SENHA']?.trim();
  if (email == null || email.isEmpty || senha == null || senha.isEmpty) return;
  final servico = Platform.environment['ND_SMTP_SERVICO']?.trim() ?? 'gmail';
  final host = Platform.environment['ND_SMTP_HOST']?.trim() ?? '';
  final porta = int.tryParse(Platform.environment['ND_SMTP_PORTA']?.trim() ?? '') ?? 587;
  final horas = int.tryParse(Platform.environment['ND_LEMBRETE_HORAS']?.trim() ?? '') ?? 24;
  await Definicoes.guardarLembretes(
    ativos: true,
    horas: horas == 2 || horas == 12 || horas == 24 ? horas : 24,
    email: email,
    senha: senha,
    servico: servico,
    host: host,
    porta: porta,
  );
  if (AmbienteSite.urlPublica != null) {
    await Definicoes.guardarUrl(AmbienteSite.urlPublica);
  }
}

Future<void> _criarGestorInicial(AgendaLocal agenda) async {
  if (await agenda.existeGestor()) return;
  final nome = AmbienteSite.gestorNome;
  final email = AmbienteSite.gestorEmail;
  final telefone = AmbienteSite.gestorTelefone;
  final senha = AmbienteSite.gestorSenha;
  if (nome == null || email == null || telefone == null || senha == null) {
    stdout.writeln(
      'Ainda não há conta de gestão. Define ND_GESTOR_NOME, ND_GESTOR_EMAIL, '
      'ND_GESTOR_TELEFONE e ND_GESTOR_SENHA no primeiro arranque.',
    );
    return;
  }
  await agenda.criarConta(
    nome: nome,
    email: email,
    telefone: telefone,
    senha: senha,
    gestor: true,
  );
  stdout.writeln('Conta de gestão criada para $email.');
}

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../data/agenda_exception.dart';

class TunelPublico {
  Process? _processo;
  bool _aEncerrar = false;

  bool get ligado => _processo != null;

  Future<void> iniciar({required String token, required String urlPublico}) async {
    if (_processo != null) return;
    final exe = await _garantirNgrok();
    await _terminarProcessoAnterior();

    final processo = await Process.start(
      exe,
      ['http', '127.0.0.1:8080', '--url', urlPublico],
      environment: {
        ...Platform.environment,
        'NGROK_AUTHTOKEN': token,
      },
    );
    _processo = processo;
    await _guardarPid(processo.pid);

    final saida = StringBuffer();
    final concluido = Completer<void>();

    void ler(String linha) {
      final limpa = linha.replaceAll(RegExp(r'\x1B\[[0-9;]*[A-Za-z]'), '').trim();
      if (limpa.isEmpty) return;
      saida.writeln(limpa);
      final minusculas = limpa.toLowerCase();
      if (minusculas.contains('started tunnel') || minusculas.contains('url=$urlPublico'.toLowerCase())) {
        if (!concluido.isCompleted) concluido.complete();
      }
      if (minusculas.startsWith('error') || minusculas.contains('err_ngrok') || minusculas.contains('failed to')) {
        if (!concluido.isCompleted) {
          concluido.completeError(AgendaException(_mensagemUtil(saida.toString())));
        }
      }
    }

    processo.stdout.transform(utf8.decoder).transform(const LineSplitter()).listen(ler);
    processo.stderr.transform(utf8.decoder).transform(const LineSplitter()).listen(ler);
    processo.exitCode.then((codigo) {
      if (!concluido.isCompleted && !_aEncerrar) {
        concluido.completeError(
          AgendaException(_mensagemUtil(saida.toString().isEmpty ? 'O túnel fechou ($codigo).' : saida.toString())),
        );
      }
    });

    try {
      await concluido.future.timeout(const Duration(seconds: 30));
    } on TimeoutException {
      await parar();
      throw AgendaException(
        'O endereço público não ficou ativo. Confirma o token e o domínio grátis do ngrok.',
      );
    } catch (erro) {
      await parar();
      if (erro is AgendaException) rethrow;
      throw AgendaException('Não foi possível publicar a agenda na internet.');
    }
  }

  Future<void> parar() async {
    _aEncerrar = true;
    final processo = _processo;
    _processo = null;
    processo?.kill();
    final pasta = await _pasta();
    final pid = await _lerPid(pasta);
    if (pid != null) {
      await Process.run('taskkill', ['/PID', '$pid', '/F']);
    }
    final ficheiro = File(p.join(pasta.path, 'ngrok.pid'));
    if (await ficheiro.exists()) await ficheiro.delete();
    _aEncerrar = false;
  }

  Future<Directory> _pasta() async {
    final base = await getApplicationSupportDirectory();
    final pasta = Directory(p.join(base.path, 'ngrok'));
    if (!await pasta.exists()) await pasta.create(recursive: true);
    return pasta;
  }

  Future<String> _garantirNgrok() async {
    final pasta = await _pasta();
    final exe = File(p.join(pasta.path, 'ngrok.exe'));
    if (await exe.exists()) return exe.path;

    final zip = File(p.join(pasta.path, 'ngrok.zip'));
    try {
      final resposta = await http
          .get(Uri.parse('https://bin.equinox.io/c/bNyj1mQVY4c/ngrok-v3-stable-windows-amd64.zip'))
          .timeout(const Duration(minutes: 2));
      if (resposta.statusCode != 200) {
        throw AgendaException('Não foi possível descarregar o ngrok (${resposta.statusCode}).');
      }
      await zip.writeAsBytes(resposta.bodyBytes, flush: true);
    } on AgendaException {
      rethrow;
    } catch (_) {
      throw AgendaException('Não foi possível descarregar o ngrok. Confirma a ligação à internet.');
    }

    final extraido = await Process.run(
      'powershell',
      [
        '-NoProfile',
        '-Command',
        'Expand-Archive -LiteralPath "${zip.path}" -DestinationPath "${pasta.path}" -Force',
      ],
    );
    if (extraido.exitCode != 0 || !await exe.exists()) {
      throw AgendaException('Não foi possível preparar o ngrok neste computador.');
    }
    return exe.path;
  }

  Future<void> _terminarProcessoAnterior() async {
    final pasta = await _pasta();
    final pid = await _lerPid(pasta);
    if (pid != null) {
      await Process.run('taskkill', ['/PID', '$pid', '/F']);
    }
  }

  Future<void> _guardarPid(int pid) async {
    final pasta = await _pasta();
    await File(p.join(pasta.path, 'ngrok.pid')).writeAsString('$pid');
  }

  Future<int?> _lerPid(Directory pasta) async {
    final ficheiro = File(p.join(pasta.path, 'ngrok.pid'));
    if (!await ficheiro.exists()) return null;
    return int.tryParse((await ficheiro.readAsString()).trim());
  }

  String _mensagemUtil(String saida) {
    final linhas = saida
        .split('\n')
        .map((linha) => linha.trim())
        .where((linha) => linha.isNotEmpty)
        .toList();
    if (linhas.isEmpty) {
      return 'Não foi possível publicar a agenda na internet.';
    }
    final ultima = linhas.last;
    if (ultima.toLowerCase().contains('authentication') || ultima.toLowerCase().contains('authtoken')) {
      return 'O token do ngrok não foi aceite.';
    }
    if (ultima.length > 280) return '${ultima.substring(0, 280)}...';
    return ultima;
  }
}

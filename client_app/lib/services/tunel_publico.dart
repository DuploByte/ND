import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../data/agenda_exception.dart';

class TunelPublico {
  Process? _processo;
  bool _terminou = false;

  bool get ligado => _processo != null;
  bool get vivo => _processo != null && !_terminou;

  Future<void> iniciar({required String token, required String urlPublico}) async {
    if (_processo != null && !_terminou) return;
    _processo = null;
    _terminou = false;
    final exe = await _garantirNgrok();
    await _terminarProcessoAnterior();
    final pasta = await _pasta();
    final log = File(p.join(pasta.path, 'ngrok.log'));
    if (await log.exists()) await log.delete();

    final processo = await Process.start(
      exe,
      [
        'http',
        '127.0.0.1:8080',
        '--log',
        log.path,
        '--log-format',
        'logfmt',
        '--url',
        urlPublico,
      ],
      environment: {
        ...Platform.environment,
        'NGROK_AUTHTOKEN': token,
      },
    );
    _processo = processo;
    await _guardarPid(processo.pid);
    processo.stdout.listen((_) {});
    processo.stderr.listen((_) {});

    var terminou = false;
    processo.exitCode.then((_) {
      terminou = true;
      _terminou = true;
    });

    final prazo = DateTime.now().add(const Duration(seconds: 30));
    while (DateTime.now().isBefore(prazo)) {
      var texto = '';
      try {
        if (await log.exists()) texto = await log.readAsString();
      } catch (_) {}
      final erro = _erroDeLog(texto);
      if (erro != null) {
        await parar();
        throw AgendaException(erro);
      }
      if (texto.toLowerCase().contains('started tunnel') || await _enderecoAtivo(urlPublico)) {
        return;
      }
      if (terminou) {
        await parar();
        throw AgendaException(
          texto.trim().isEmpty
              ? 'O ngrok fechou antes de publicar o endereço.'
              : _erroDeLog(texto) ?? 'O ngrok fechou antes de publicar o endereço.',
        );
      }
      await Future<void>.delayed(const Duration(milliseconds: 400));
    }

    await parar();
    throw AgendaException(
      'O endereço público não ficou ativo. Confirma o token e o domínio grátis do ngrok.',
    );
  }

  Future<bool> publicado(String urlPublico) => _enderecoAtivo(urlPublico);

  Future<bool> _enderecoAtivo(String urlPublico) async {
    for (var porta = 4040; porta <= 4043; porta++) {
      try {
        final resposta = await http
            .get(Uri.parse('http://127.0.0.1:$porta/api/tunnels'))
            .timeout(const Duration(seconds: 1));
        if (resposta.statusCode == 200 && resposta.body.contains(urlPublico)) {
          return true;
        }
      } catch (_) {}
    }
    return false;
  }

  String? _erroDeLog(String texto) {
    final minusculas = texto.toLowerCase();
    if (minusculas.contains('already online') || minusculas.contains('err_ngrok_334')) {
      return 'Este endereço já está a ser usado por outro ngrok. Fecha essa janela e tenta outra vez.';
    }
    if (minusculas.contains('authentication failed') ||
        (minusculas.contains('authtoken') && minusculas.contains('err_ngrok'))) {
      return 'O token do ngrok não foi aceite.';
    }
    if (minusculas.contains('failed to start tunnel')) {
      return 'O ngrok não aceitou este endereço. Confirma o domínio grátis.';
    }
    return null;
  }

  Future<void> parar() async {
    final processo = _processo;
    _processo = null;
    _terminou = false;
    processo?.kill();
    final pasta = await _pasta();
    final pid = await _lerPid(pasta);
    if (pid != null) {
      await Process.run('taskkill', ['/PID', '$pid', '/F']);
    }
    final ficheiro = File(p.join(pasta.path, 'ngrok.pid'));
    if (await ficheiro.exists()) await ficheiro.delete();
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

}

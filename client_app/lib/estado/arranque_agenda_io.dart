import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../data/agenda_exception.dart';
import '../data/agenda_local.dart';
import '../services/aviso_windows.dart';
import '../services/definicoes.dart';
import '../services/lembrete_automatico.dart';
import '../services/servidor_agenda.dart';
import '../services/tunel_publico.dart';
import '../util/url_agenda.dart';
import 'agenda_estado.dart';
import 'lembrete_estado.dart';

final _tunel = TunelPublico();
final _lembretes = LembreteAutomatico();
ServidorAgenda? _servidor;
Timer? _vigia;
bool _aLigar = false;

Future<void> arranqueAgenda(AgendaEstado estado) async {
  _impedirSuspensao();
  unawaited(_manterPcAcordado());
  unawaited(_vigiaDoWindows());
  final local = await AgendaLocal.abrir();
  estado.definirRepositorio(local, local: local);
  _lembretes.aoAvisar = (titulo, corpo) {
    LembreteEstado.instancia.definir(corpo);
    unawaited(AvisoWindows.mostrar(titulo, corpo));
  };
  _lembretes.ligar(local);

  estado.ligarInternet = () => _ligarInternet(estado);
  estado.pararInternet = () => _pararInternet(estado);

  _servidor = ServidorAgenda(local);
  _servidor!.internetLigada = () => _tunel.vivo && estado.servidorLigado;
  _servidor!.erroPublico = () => estado.erroServidor;
  _servidor!.publicar = ({required String token, required String url}) async {
    final normalizada = normalizarUrlPublico(url);
    if (normalizada == null) {
      return 'Indica o endereço público.';
    }
    await Definicoes.guardarTokenNgrok(token);
    await Definicoes.guardarUrl(normalizada);
    return _ligarInternet(estado);
  };
  _servidor!.retirar = () => _pararInternet(estado);

  try {
    await _servidor!.iniciar();
    estado.siteLocalAberto = true;
  } catch (erro) {
    estado.erroInicial = erro.toString();
  }

  if (await Definicoes.servidorAtivo()) {
    await _ligarInternet(estado);
  } else {
    estado.aplicarInternet(ligado: false, url: await Definicoes.url());
  }

  _vigia?.cancel();
  _vigia = Timer.periodic(const Duration(seconds: 15), (_) => _reporTunel(estado));
}

Future<String?> _ligarInternet(AgendaEstado estado) async {
  if (_tunel.vivo && estado.servidorLigado) return null;
  if (_aLigar) return estado.erroServidor;
  final local = estado.local;
  if (local == null) {
    const erro = 'A agenda deste computador ainda não está aberta.';
    estado.aplicarInternet(ligado: false, erro: erro);
    return erro;
  }

  final url = await Definicoes.url();
  final token = await Definicoes.tokenNgrok();
  if (url == null || token == null) {
    const erro = 'Preenche o token e o endereço público.';
    estado.aplicarInternet(ligado: false, erro: erro);
    return erro;
  }

  _aLigar = true;
  try {
    _servidor ??= ServidorAgenda(local);
    if (!(_servidor!.ligado)) await _servidor!.iniciar();
    await _tunel.iniciar(token: token, urlPublico: url);
    await Definicoes.guardarServidorAtivo(true);
    await _sincronizarEnderecoNoProjeto(url);
    estado.siteLocalAberto = true;
    estado.aplicarInternet(ligado: true, url: url);
    return null;
  } on AgendaException catch (erro) {
    await _tunel.parar();
    estado.aplicarInternet(ligado: false, erro: erro.mensagem);
    return erro.mensagem;
  } catch (_) {
    await _tunel.parar();
    const erro = 'Não foi possível publicar o site na internet.';
    estado.aplicarInternet(ligado: false, erro: erro);
    return erro;
  } finally {
    _aLigar = false;
  }
}

Future<void> _pararInternet(AgendaEstado estado) async {
  await _tunel.parar();
  await Definicoes.guardarServidorAtivo(false);
  estado.aplicarInternet(ligado: false, url: await Definicoes.url());
}

Future<void> _reporTunel(AgendaEstado estado) async {
  _impedirSuspensao();
  if (!await Definicoes.servidorAtivo()) return;
  final url = await Definicoes.url();
  if (url == null) return;
  if (_tunel.vivo && await _tunel.publicado(url)) return;
  if (_tunel.vivo) await _tunel.parar();
  await _ligarInternet(estado);
}

Future<void> _sincronizarEnderecoNoProjeto(String url) async {
  var dir = Directory.current;
  for (var i = 0; i < 8; i++) {
    final candidatos = [
      File(p.join(dir.path, 'lib', 'configuracao.dart')),
      File(p.join(dir.path, 'client_app', 'lib', 'configuracao.dart')),
    ];
    for (final ficheiro in candidatos) {
      if (!await ficheiro.exists()) continue;
      await ficheiro.writeAsString(
        '/// Endereço público da agenda.\n'
        'const String enderecoAgenda = ${jsonEncode(url)};\n',
      );
      return;
    }
    final pai = dir.parent;
    if (pai.path == dir.path) return;
    dir = pai;
  }
}

void _impedirSuspensao() {
  try {
    final kernel = DynamicLibrary.open('kernel32.dll');
    final pedir = kernel.lookupFunction<Uint32 Function(Uint32), int Function(int)>(
      'SetThreadExecutionState',
    );
    pedir(0x80000000 | 0x00000001 | 0x00000040);
  } catch (_) {}
}

Future<void> _manterPcAcordado() async {
  try {
    await Process.run('powercfg', ['/change', 'standby-timeout-ac', '0']);
    await Process.run('powercfg', ['/change', 'hibernate-timeout-ac', '0']);
  } catch (_) {}
}

Future<void> _vigiaDoWindows() async {
  try {
    final exe = Platform.resolvedExecutable.replaceAll("'", "''");
    final pasta = p.dirname(Platform.resolvedExecutable).replaceAll("'", "''");
    final apoio = Platform.environment['APPDATA'];
    if (apoio == null || apoio.isEmpty) return;
    final base = Platform.environment['LOCALAPPDATA'];
    if (base == null || base.isEmpty) return;
    final script = File(p.join(base, 'NatureDerme', 'manter_site.ps1'));
    await script.parent.create(recursive: true);
    final ficheiro = script.path.replaceAll("'", "''");
    await script.writeAsString(
      "\$lock = Join-Path \$env:LOCALAPPDATA 'NatureDerme\\manter_site.lock'\r\n"
      "if (Test-Path \$lock) {\r\n"
      "  \$id = Get-Content \$lock -ErrorAction SilentlyContinue\r\n"
      "  if (\$id -and (Get-Process -Id \$id -ErrorAction SilentlyContinue)) { exit 0 }\r\n"
      "}\r\n"
      "Set-Content -Path \$lock -Value \$PID\r\n"
      "\$exe = '$exe'\r\n"
      "\$pasta = '$pasta'\r\n"
      "while (\$true) {\r\n"
      "  \$proc = Get-Process client_app -ErrorAction SilentlyContinue\r\n"
      "  if (-not \$proc) { Start-Process -FilePath \$exe -WorkingDirectory \$pasta }\r\n"
      "  Start-Sleep -Seconds 15\r\n"
      "}\r\n",
    );
    final destino = p.join(apoio, r'Microsoft\Windows\Start Menu\Programs\Startup', 'Nature Derme.lnk');
    final powershell = p.join(
      Platform.environment['SystemRoot'] ?? r'C:\Windows',
      r'System32\WindowsPowerShell\v1.0\powershell.exe',
    );
    final argumentos = "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File \"$ficheiro\"";
    await Process.run('powershell', [
      '-NoProfile',
      '-Command',
      "\$s = New-Object -ComObject WScript.Shell; "
          "\$l = \$s.CreateShortcut('$destino'); "
          "\$l.TargetPath = '$powershell'; "
          "\$l.Arguments = '$argumentos'; "
          "\$l.WindowStyle = 7; "
          "\$l.Save(); "
          "Start-Process -FilePath '$powershell' -ArgumentList '$argumentos'",
    ]);
  } catch (_) {}
}

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../configuracao.dart';
import '../data/agenda_exception.dart';
import '../data/agenda_local.dart';
import '../data/agenda_remota.dart';
import '../data/agenda_repository.dart';
import '../services/definicoes.dart';
import '../services/servidor_agenda.dart';
import '../services/tunel_publico.dart';
import '../util/papel.dart';
import '../util/url_agenda.dart';

class AgendaEstado extends ChangeNotifier {
  AgendaEstado._();

  static final AgendaEstado instancia = AgendaEstado._();

  AgendaRepository? _repo;
  AgendaLocal? _local;
  ServidorAgenda? _servidor;
  final TunelPublico _tunel = TunelPublico();
  bool _aLigar = false;

  bool servidorLigado = false;
  String? enderecoPublico;
  String? erroServidor;
  String? erroInicial;

  bool get pronta => _repo != null;
  bool get remota => _repo is AgendaRemota;

  AgendaRepository get repositorio {
    final repo = _repo;
    if (repo == null) {
      throw AgendaException('A agenda ainda não está pronta.');
    }
    return repo;
  }

  Future<void> iniciar() async {
    if (eGestorWindows) {
      _local = await AgendaLocal.abrir();
      _repo = _local;
      if (await Definicoes.servidorAtivo()) {
        await ligarServidor();
      } else {
        notifyListeners();
      }
      return;
    }

    if (eClienteTelefone) {
      final fixo = enderecoAgenda.trim();
      final url = fixo.isNotEmpty ? fixo : await Definicoes.url();
      if (url != null && url.isNotEmpty) {
        _repo = AgendaRemota(url);
      }
      notifyListeners();
      return;
    }

    notifyListeners();
  }

  Future<void> usarLocal() async {
    await Definicoes.guardarUrl(null);
    _local ??= await AgendaLocal.abrir();
    _repo = _local;
    notifyListeners();
  }

  Future<void> usarRemoto(String url) async {
    final normalizada = normalizarUrlPublico(url);
    if (normalizada == null) {
      throw AgendaException('Indica o endereço do computador da clínica.');
    }
    await AgendaRemota.verificar(normalizada);
    await pararServidor();
    await Definicoes.guardarUrl(normalizada);
    _repo = AgendaRemota(normalizada);
    notifyListeners();
  }

  Future<String?> ligarServidor() async {
    if (servidorLigado) return null;
    if (_aLigar) return erroServidor;
    final local = _local;
    if (local == null) {
      erroServidor = 'A agenda deste dispositivo ainda não está aberta.';
      notifyListeners();
      return erroServidor;
    }

    final url = await Definicoes.url();
    final token = await Definicoes.tokenNgrok();
    if (url == null || token == null) {
      erroServidor = 'Preenche o token e o endereço público.';
      notifyListeners();
      return erroServidor;
    }

    _aLigar = true;
    try {
      _servidor ??= ServidorAgenda(local);
      await _servidor!.iniciar();
      await _tunel.iniciar(token: token, urlPublico: url);
      enderecoPublico = url;
      await _sincronizarEnderecoNoProjeto(url);
      servidorLigado = true;
      erroServidor = null;
      await Definicoes.guardarServidorAtivo(true);
      notifyListeners();
      return null;
    } on AgendaException catch (erro) {
      await _tunel.parar();
      await _servidor?.parar();
      _servidor = null;
      erroServidor = erro.mensagem;
      servidorLigado = false;
      notifyListeners();
      return erro.mensagem;
    } catch (_) {
      await _tunel.parar();
      await _servidor?.parar();
      _servidor = null;
      erroServidor = 'Não foi possível publicar a agenda na internet.';
      servidorLigado = false;
      notifyListeners();
      return erroServidor;
    } finally {
      _aLigar = false;
    }
  }

  Future<void> pararServidor() async {
    await _tunel.parar();
    await _servidor?.parar();
    _servidor = null;
    servidorLigado = false;
    enderecoPublico = null;
    erroServidor = null;
    await Definicoes.guardarServidorAtivo(false);
    notifyListeners();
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
          '/// Endereço público da agenda. Os telemóveis usam este valor.\n'
          'const String enderecoAgenda = ${jsonEncode(url)};\n',
        );
        return;
      }
      final pai = dir.parent;
      if (pai.path == dir.path) return;
      dir = pai;
    }
  }
}

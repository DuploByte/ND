import 'package:flutter/foundation.dart';

import '../data/agenda_exception.dart';
import '../data/agenda_local.dart';
import '../data/agenda_remota.dart';
import '../data/agenda_repository.dart';
import 'arranque_agenda.dart' if (dart.library.io) 'arranque_agenda_io.dart';

class AgendaEstado extends ChangeNotifier {
  AgendaEstado._();

  static final AgendaEstado instancia = AgendaEstado._();

  AgendaRepository? _repo;
  AgendaLocal? _local;

  Future<String?> Function()? ligarInternet;
  Future<void> Function()? pararInternet;

  bool servidorLigado = false;
  bool siteLocalAberto = false;
  String? enderecoPublico;
  String? erroServidor;
  String? erroInicial;

  bool get pronta => _repo != null;

  AgendaRepository? get repositorioOrNull => _repo;
  bool get remota => _repo is AgendaRemota;

  AgendaRepository get repositorio {
    final repo = _repo;
    if (repo == null) {
      throw AgendaException('A agenda ainda não está pronta.');
    }
    return repo;
  }

  AgendaLocal? get local => _local;

  void definirRepositorio(AgendaRepository repo, {AgendaLocal? local}) {
    _repo = repo;
    _local = local;
    notifyListeners();
  }

  void aplicarInternet({required bool ligado, String? url, String? erro}) {
    servidorLigado = ligado;
    enderecoPublico = url;
    erroServidor = erro;
    notifyListeners();
  }

  Future<void> iniciar() => arranqueAgenda(this);

  Future<String?> ligarServidor() async {
    final acao = ligarInternet;
    if (acao == null) {
      return 'O site publica-se no computador da clínica.';
    }
    return acao();
  }

  Future<void> pararServidor() async {
    final acao = pararInternet;
    if (acao == null) return;
    await acao();
  }

  Future<void> usarRemoto(String url) async {
    throw AgendaException('O site abre-se no endereço público. Não é preciso configurá-lo à parte.');
  }
}

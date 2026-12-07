import 'package:flutter/foundation.dart';

import '../data/agenda_local.dart';
import '../data/agenda_remota.dart';
import '../models/conta_cliente.dart';
import '../services/cliente_sessao.dart';
import 'agenda_estado.dart';

class ClienteEstado extends ChangeNotifier {
  ClienteEstado._();

  static final instancia = ClienteEstado._();

  ContaCliente? conta;

  void definir(ContaCliente? nova) {
    conta = nova;
    notifyListeners();
  }

  Future<void> restaurar() async {
    if (!AgendaEstado.instancia.pronta) {
      conta = null;
      notifyListeners();
      return;
    }
    final repo = AgendaEstado.instancia.repositorio;
    if (repo is AgendaLocal) {
      try {
        final token = await ClienteSessao.token();
        conta = token == null ? null : await repo.contaPorToken(token);
        if (conta == null) await ClienteSessao.guardar(null);
      } catch (_) {
        conta = null;
      }
      notifyListeners();
      return;
    }
    if (repo is! AgendaRemota) {
      conta = null;
      notifyListeners();
      return;
    }
    try {
      conta = await repo.contaAtual();
      if (conta == null) await ClienteSessao.guardar(null);
    } catch (_) {
      conta = null;
    }
    notifyListeners();
  }

  Future<void> sair() async {
    await ClienteSessao.guardar(null);
    conta = null;
    notifyListeners();
  }
}

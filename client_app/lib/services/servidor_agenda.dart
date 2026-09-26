import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';

import '../data/agenda_exception.dart';
import '../data/agenda_repository.dart';
import '../util/tempo.dart';

class ServidorAgenda {
  ServidorAgenda(this._agenda);

  static const porta = 8080;

  final AgendaRepository _agenda;
  HttpServer? _http;

  bool get ligado => _http != null;

  Future<void> iniciar() async {
    if (_http != null) return;
    final router = Router()
      ..get('/', (Request request) {
        return _json({'status': 'ok', 'app': 'ND'});
      })
      ..get('/booking/servicos', (Request request) async {
        final lista = await _agenda.listarServicosAtivos();
        return _json(lista.map((servico) => servico.toJson()).toList());
      })
      ..get('/booking/staff/<servicoId>', (Request request, String servicoId) async {
        final id = int.tryParse(servicoId);
        if (id == null) throw AgendaException('Serviço inválido.');
        final lista = await _agenda.listarStaffDoServico(id);
        return _json(lista.map((pessoa) => pessoa.toJson()).toList());
      })
      ..get('/booking/slots', (Request request) async {
        final params = request.url.queryParameters;
        final staffId = _inteiro(params['staff_id'], 'staff_id');
        final servicoId = _inteiro(params['servico_id'], 'servico_id');
        final dia = parseDataIso(params['dia'] ?? '');
        final slots = await _agenda.obterSlots(
          staffId: staffId,
          servicoId: servicoId,
          dia: dia,
        );
        return _json(slots);
      })
      ..post('/booking/marcacoes', (Request request) async {
        final dados = await _corpo(request);
        final marcacao = await _agenda.criarMarcacao(
          clienteNome: _texto(dados['cliente_nome'], 'nome'),
          clienteEmail: _opcional(dados['cliente_email']),
          clienteTelefone: _opcional(dados['cliente_telefone']),
          staffId: _inteiroValor(dados['staff_id'], 'staff_id'),
          servicoId: _inteiroValor(dados['servico_id'], 'servico_id'),
          data: parseDataIso(_texto(dados['data'], 'data')),
          horaInicio: _texto(dados['hora_inicio'], 'hora'),
          notas: _opcional(dados['notas']),
        );
        return _json(marcacao.toJson());
      });

    try {
      _http = await shelf_io.serve(_tratar(router.call), InternetAddress.anyIPv4, porta);
    } on SocketException {
      throw AgendaException(
        'A porta $porta já está a ser usada. Fecha o que a estiver a ocupar e tenta outra vez.',
      );
    }
  }

  Future<void> parar() async {
    await _http?.close(force: true);
    _http = null;
  }

  Handler _tratar(Handler seguinte) {
    return (Request request) async {
      try {
        return await seguinte(request);
      } on AgendaException catch (erro) {
        return _json({'detail': erro.mensagem}, estado: erro.estadoHttp);
      } catch (_) {
        return _json(
          {'detail': 'Ocorreu um erro ao tratar o pedido.'},
          estado: 500,
        );
      }
    };
  }
}

Response _json(Object dados, {int estado = 200}) {
  return Response(
    estado,
    body: jsonEncode(dados),
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

Future<Map<String, dynamic>> _corpo(Request request) async {
  final bruto = await request.readAsString();
  final dados = jsonDecode(bruto);
  if (dados is! Map) throw AgendaException('Pedido inválido.');
  return Map<String, dynamic>.from(dados);
}

int _inteiro(String? valor, String campo) {
  final numero = int.tryParse(valor ?? '');
  if (numero == null) throw AgendaException('Campo $campo inválido.');
  return numero;
}

int _inteiroValor(Object? valor, String campo) {
  if (valor is int) return valor;
  if (valor is num) return valor.toInt();
  if (valor is String) return _inteiro(valor, campo);
  throw AgendaException('Campo $campo inválido.');
}

String _texto(Object? valor, String campo) {
  final texto = _opcional(valor);
  if (texto == null) throw AgendaException('Preenche o $campo.');
  return texto;
}

String? _opcional(Object? valor) {
  if (valor == null) return null;
  if (valor is! String) throw AgendaException('Pedido inválido.');
  final limpo = valor.trim();
  return limpo.isEmpty ? null : limpo;
}

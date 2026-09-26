import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/horario.dart';
import '../models/marcacao.dart';
import '../models/servico.dart';
import '../models/staff.dart';
import '../util/tempo.dart';
import 'agenda_exception.dart';
import 'agenda_repository.dart';

class AgendaRemota implements AgendaRepository {
  AgendaRemota(this.baseUrl);

  final String baseUrl;
  final http.Client _cliente = http.Client();

  static const _cabecalhos = {
    'ngrok-skip-browser-warning': 'true',
    'user-agent': 'NatureDerme/0.2',
  };

  static Future<void> verificar(String url) async {
    final cliente = http.Client();
    try {
      final resposta = await cliente
          .get(Uri.parse('$url/'), headers: _cabecalhos)
          .timeout(const Duration(seconds: 8));
      if (resposta.statusCode != 200) {
        throw AgendaException(
          'O computador respondeu com um erro (${resposta.statusCode}).',
        );
      }
    } on TimeoutException {
      throw AgendaException(
        'O computador da clínica não respondeu. Confirma que está ligado e com as marcações na internet ativas.',
      );
    } on AgendaException {
      rethrow;
    } catch (_) {
      throw AgendaException(
        'Não foi possível ligar a $url. Confirma o endereço.',
      );
    } finally {
      cliente.close();
    }
  }

  @override
  Future<List<Servico>> listarServicosAtivos() async {
    final resposta = await _get('/booking/servicos');
    return (resposta as List)
        .map((item) => Servico.fromMap(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  @override
  Future<List<Staff>> listarStaffDoServico(int servicoId) async {
    final resposta = await _get('/booking/staff/$servicoId');
    return (resposta as List)
        .map((item) => Staff.fromMap(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  @override
  Future<List<String>> obterSlots({
    required int staffId,
    required int servicoId,
    required DateTime dia,
  }) async {
    final resposta = await _getUri(
      Uri.parse('$baseUrl/booking/slots').replace(
        queryParameters: {
          'staff_id': '$staffId',
          'servico_id': '$servicoId',
          'dia': dataIso(soData(dia)),
        },
      ),
    );
    return (resposta as List).map((item) => item.toString()).toList();
  }

  @override
  Future<Marcacao> criarMarcacao({
    required String clienteNome,
    String? clienteEmail,
    String? clienteTelefone,
    required int staffId,
    required int servicoId,
    required DateTime data,
    required String horaInicio,
    String? notas,
  }) async {
    final resposta = await _post('/booking/marcacoes', {
      'cliente_nome': clienteNome,
      'cliente_email': clienteEmail,
      'cliente_telefone': clienteTelefone,
      'staff_id': staffId,
      'servico_id': servicoId,
      'data': dataIso(soData(data)),
      'hora_inicio': horaInicio,
      'notas': notas,
    });
    return Marcacao.fromMap(Map<String, dynamic>.from(resposta as Map));
  }

  @override
  Future<List<Servico>> listarServicos() => _soNoDispositivo();

  @override
  Future<Servico> criarServico({
    required String nome,
    required int duracaoMinutos,
    double? preco,
  }) =>
      _soNoDispositivo();

  @override
  Future<void> atualizarServico(Servico servico) => _soNoDispositivo();

  @override
  Future<String?> apagarServico(int id) => _soNoDispositivo();

  @override
  Future<List<Staff>> listarStaff() => _soNoDispositivo();

  @override
  Future<Staff> criarStaff({
    required String nome,
    String? email,
    String? telefone,
  }) =>
      _soNoDispositivo();

  @override
  Future<void> atualizarStaff(Staff staff) => _soNoDispositivo();

  @override
  Future<String?> apagarStaff(int id) => _soNoDispositivo();

  @override
  Future<List<int>> servicosDoStaff(int staffId) => _soNoDispositivo();

  @override
  Future<void> definirServicosDoStaff(int staffId, List<int> servicoIds) =>
      _soNoDispositivo();

  @override
  Future<List<Horario>> listarHorarios(int staffId) => _soNoDispositivo();

  @override
  Future<Horario> criarHorario({
    required int staffId,
    required int diaSemana,
    required String horaInicio,
    required String horaFim,
  }) =>
      _soNoDispositivo();

  @override
  Future<void> apagarHorario(int id) => _soNoDispositivo();

  @override
  Future<List<Marcacao>> listarMarcacoes() => _soNoDispositivo();

  @override
  Future<void> cancelarMarcacao(int id) => _soNoDispositivo();

  Future<T> _soNoDispositivo<T>() {
    throw AgendaException(
      'A gestão faz-se no dispositivo onde a agenda está guardada.',
    );
  }

  Future<dynamic> _get(String caminho) => _getUri(Uri.parse('$baseUrl$caminho'));

  Future<dynamic> _getUri(Uri uri) {
    return _pedir(() => _cliente.get(uri, headers: _cabecalhos));
  }

  Future<dynamic> _post(String caminho, Map<String, dynamic> corpo) {
    return _pedir(
      () => _cliente.post(
        Uri.parse('$baseUrl$caminho'),
        headers: {
          ..._cabecalhos,
          'content-type': 'application/json; charset=utf-8',
        },
        body: jsonEncode(corpo),
      ),
    );
  }

  Future<dynamic> _pedir(Future<http.Response> Function() pedido) async {
    try {
      final resposta = await pedido().timeout(const Duration(seconds: 20));
      return _tratar(resposta);
    } on TimeoutException {
      throw AgendaException(
        'O computador da clínica não respondeu. Confirma que está ligado e com as marcações na internet ativas.',
      );
    } on AgendaException {
      rethrow;
    } catch (_) {
      throw AgendaException(
        'Não foi possível ligar ao computador da clínica. Confirma que está ligado.',
      );
    }
  }

  dynamic _tratar(http.Response resposta) {
    if (resposta.statusCode >= 200 && resposta.statusCode < 300) {
      if (resposta.body.isEmpty) return null;
      final texto = utf8.decode(resposta.bodyBytes).trimLeft();
      if (texto.startsWith('<')) {
        throw AgendaException(
          'O endereço público não devolveu a agenda. Confirma o domínio do ngrok.',
        );
      }
      return jsonDecode(texto);
    }
    var mensagem = 'Ocorreu um erro (${resposta.statusCode}).';
    try {
      final corpo = jsonDecode(utf8.decode(resposta.bodyBytes));
      if (corpo is Map && corpo['detail'] != null) {
        mensagem = corpo['detail'].toString();
      }
    } catch (_) {}
    throw AgendaException(mensagem, estadoHttp: resposta.statusCode);
  }
}

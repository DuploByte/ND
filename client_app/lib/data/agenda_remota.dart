import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/conta_cliente.dart';
import '../models/horario.dart';
import '../models/marcacao.dart';
import '../models/servico.dart';
import '../models/staff.dart';
import '../services/cliente_sessao.dart';
import '../util/tempo.dart';
import 'agenda_exception.dart';
import 'agenda_repository.dart';

class AgendaRemota implements AgendaRepository {
  AgendaRemota(this.baseUrl);

  final String baseUrl;
  final http.Client _cliente = http.Client();

  static Future<Map<String, String>> cabecalhos({bool admin = false}) async {
    final token = await ClienteSessao.token();
    return {
      'ngrok-skip-browser-warning': 'true',
      'user-agent': 'NatureDerme/0.2',
      if (token != null) 'authorization': 'Bearer $token',
      if (admin) 'x-natureza': 'gestao',
    };
  }

  Future<ContaCliente> criarConta({
    required String nome,
    required String email,
    required String telefone,
    required String senha,
  }) async {
    final resposta = await _post('/booking/conta', {
      'nome': nome,
      'email': email,
      'telefone': telefone,
      'senha': senha,
    });
    final conta = ContaCliente.fromMap(Map<String, dynamic>.from(resposta as Map));
    await ClienteSessao.guardar(conta.token);
    return conta;
  }

  Future<ContaCliente> entrar({required String email, required String senha}) async {
    final resposta = await _post('/booking/entrar', {
      'email': email,
      'senha': senha,
    });
    final conta = ContaCliente.fromMap(Map<String, dynamic>.from(resposta as Map));
    await ClienteSessao.guardar(conta.token);
    return conta;
  }

  Future<ContaCliente?> contaAtual() async {
    if (await ClienteSessao.token() == null) return null;
    try {
      final resposta = await _get('/booking/conta');
      return ContaCliente.fromMap(Map<String, dynamic>.from(resposta as Map));
    } on AgendaException catch (erro) {
      if (erro.estadoHttp == 401) return null;
      rethrow;
    }
  }

  static Future<void> verificar(String url) async {
    final cliente = http.Client();
    try {
      final resposta = await cliente
          .get(Uri.parse('$url/'), headers: await cabecalhos())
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
    String? emailLembrete,
    String? clienteTelefone,
    required int staffId,
    required int servicoId,
    required DateTime data,
    required String horaInicio,
    String? notas,
    bool comoGestor = false,
  }) async {
    final caminho = comoGestor ? '/admin/marcacoes' : '/booking/marcacoes';
    final resposta = await _post(caminho, {
      'cliente_nome': clienteNome,
      'cliente_email': clienteEmail,
      'email_lembrete': emailLembrete,
      'cliente_telefone': clienteTelefone,
      'staff_id': staffId,
      'servico_id': servicoId,
      'data': dataIso(soData(data)),
      'hora_inicio': horaInicio,
      'notas': notas,
    }, admin: comoGestor);
    return Marcacao.fromMap(Map<String, dynamic>.from(resposta as Map));
  }

  @override
  Future<List<Servico>> listarServicos() async {
    final resposta = await _get('/admin/servicos', admin: true);
    return _servicos(resposta);
  }

  @override
  Future<Servico> criarServico({
    required String nome,
    required int duracaoMinutos,
    double? preco,
  }) async {
    final resposta = await _post('/admin/servicos', {
      'nome': nome,
      'duracao_minutos': duracaoMinutos,
      'preco': preco,
    }, admin: true);
    return Servico.fromMap(Map<String, dynamic>.from(resposta as Map));
  }

  @override
  Future<void> atualizarServico(Servico servico) async {
    await _put('/admin/servicos/${servico.id}', servico.toJson());
  }

  @override
  Future<String?> apagarServico(int id) async {
    final resposta = await _delete('/admin/servicos/$id');
    return _aviso(resposta);
  }

  @override
  Future<List<Staff>> listarStaff() async {
    final resposta = await _get('/admin/staff', admin: true);
    return _staff(resposta);
  }

  @override
  Future<Staff> criarStaff({
    required String nome,
    String? email,
    String? telefone,
  }) async {
    final resposta = await _post('/admin/staff', {
      'nome': nome,
      'email': email,
      'telefone': telefone,
    }, admin: true);
    return Staff.fromMap(Map<String, dynamic>.from(resposta as Map));
  }

  @override
  Future<void> atualizarStaff(Staff staff) async {
    await _put('/admin/staff/${staff.id}', staff.toJson());
  }

  @override
  Future<String?> apagarStaff(int id) async {
    final resposta = await _delete('/admin/staff/$id');
    return _aviso(resposta);
  }

  @override
  Future<List<int>> servicosDoStaff(int staffId) async {
    final resposta = await _get('/admin/staff/$staffId/servicos', admin: true);
    return (resposta as List).map((item) => item as int).toList();
  }

  @override
  Future<void> definirServicosDoStaff(int staffId, List<int> servicoIds) async {
    await _put('/admin/staff/$staffId/servicos', {'ids': servicoIds});
  }

  @override
  Future<List<Horario>> listarHorarios(int staffId) async {
    final resposta = await _get('/admin/staff/$staffId/horarios', admin: true);
    return (resposta as List)
        .map((item) => Horario.fromMap(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  @override
  Future<Horario> criarHorario({
    required int staffId,
    required int diaSemana,
    required String horaInicio,
    required String horaFim,
  }) async {
    final resposta = await _post('/admin/horarios', {
      'staff_id': staffId,
      'dia_semana': diaSemana,
      'hora_inicio': horaInicio,
      'hora_fim': horaFim,
    }, admin: true);
    return Horario.fromMap(Map<String, dynamic>.from(resposta as Map));
  }

  @override
  Future<void> apagarHorario(int id) async {
    await _delete('/admin/horarios/$id');
  }

  Future<List<Marcacao>> listarMinhasMarcacoes() async {
    final resposta = await _get('/booking/marcacoes');
    return (resposta as List)
        .map((item) => Marcacao.fromMap(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<List<Staff>> listarProfissionais() async {
    final resposta = await _get('/booking/profissionais');
    return (resposta as List)
        .map((item) => Staff.fromMap(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  @override
  Future<List<Marcacao>> listarMarcacoes() async {
    final resposta = await _get('/admin/marcacoes', admin: true);
    return (resposta as List)
        .map((item) => Marcacao.fromMap(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  @override
  Future<void> cancelarMarcacao(int id) async {
    await _delete('/admin/marcacoes/$id');
  }

  Future<List<String>> listarEmailsGestao() async {
    final resposta = await _get('/admin/gestores', admin: true);
    return (resposta as List).map((item) => item.toString()).toList();
  }

  Future<List<String>> associarEmailGestao(String email) async {
    final resposta = await _post('/admin/gestores', {'email': email}, admin: true);
    return (resposta as List).map((item) => item.toString()).toList();
  }

  Future<List<String>> retirarEmailGestao(String email) async {
    final resposta = await _post('/admin/gestores/retirar', {'email': email}, admin: true);
    return (resposta as List).map((item) => item.toString()).toList();
  }

  Future<Map<String, dynamic>> lerLembretes() async {
    final resposta = await _get('/admin/lembretes', admin: true);
    return Map<String, dynamic>.from(resposta as Map);
  }

  Future<void> guardarLembretes(Map<String, dynamic> dados) async {
    await _put('/admin/lembretes', dados);
  }

  Future<void> testarLembretes() async {
    await _post('/admin/lembretes/teste', {}, admin: true);
  }

  Future<Map<String, dynamic>> lerInternet() async {
    final resposta = await _get('/admin/publico', admin: true);
    return Map<String, dynamic>.from(resposta as Map);
  }

  Future<Map<String, dynamic>> definirInternet({
    required String token,
    required String url,
    required bool ligar,
  }) async {
    final resposta = await _post('/admin/publico', {
      'token': token,
      'url': url,
      'ligar': ligar,
    }, admin: true);
    return Map<String, dynamic>.from(resposta as Map);
  }

  List<Servico> _servicos(dynamic resposta) {
    return (resposta as List)
        .map((item) => Servico.fromMap(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  List<Staff> _staff(dynamic resposta) {
    return (resposta as List)
        .map((item) => Staff.fromMap(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  String? _aviso(dynamic resposta) {
    if (resposta is! Map) return null;
    final aviso = resposta['aviso'];
    if (aviso is String && aviso.trim().isNotEmpty) return aviso;
    return null;
  }

  Future<dynamic> _get(String caminho, {bool admin = false}) =>
      _getUri(Uri.parse('$baseUrl$caminho'), admin: admin);

  Future<dynamic> _getUri(Uri uri, {bool admin = false}) async {
    final extras = await cabecalhos(admin: admin);
    return _pedir(() => _cliente.get(uri, headers: extras));
  }

  Future<dynamic> _post(String caminho, Map<String, dynamic> corpo, {bool admin = false}) async {
    final extras = await cabecalhos(admin: admin || caminho.startsWith('/admin'));
    return _pedir(
      () => _cliente.post(
        Uri.parse('$baseUrl$caminho'),
        headers: {
          ...extras,
          'content-type': 'application/json; charset=utf-8',
        },
        body: jsonEncode(corpo),
      ),
    );
  }

  Future<dynamic> _put(String caminho, Map<String, dynamic> corpo) async {
    final extras = await cabecalhos(admin: true);
    return _pedir(
      () => _cliente.put(
        Uri.parse('$baseUrl$caminho'),
        headers: {
          ...extras,
          'content-type': 'application/json; charset=utf-8',
        },
        body: jsonEncode(corpo),
      ),
    );
  }

  Future<dynamic> _delete(String caminho) async {
    final extras = await cabecalhos(admin: true);
    return _pedir(() => _cliente.delete(Uri.parse('$baseUrl$caminho'), headers: extras));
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

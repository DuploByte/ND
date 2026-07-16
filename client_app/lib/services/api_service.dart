import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/servico.dart';
import '../models/staff.dart';

class ApiException implements Exception {
  final String mensagem;
  ApiException(this.mensagem);
  @override
  String toString() => mensagem;
}

class ApiService {
  /// URL da API. Agora que o backend está online no Render, este é o
  /// endereço fixo — já não precisas de trocar consoante emulador/telemóvel/PC.
  /// Se um dia quiseres voltar a testar contra o backend local, troca
  /// temporariamente para 'http://localhost:8000' (desktop) ou
  /// 'http://10.0.2.2:8000' (emulador Android).
  static const String baseUrl = 'https://nd-bym6.onrender.com';

  Future<List<Servico>> listarServicos() async {
    final resposta = await _get('/booking/servicos');
    return (resposta as List).map((e) => Servico.fromJson(e)).toList();
  }

  Future<List<Staff>> listarStaffDoServico(int servicoId) async {
    final resposta = await _get('/booking/staff/$servicoId');
    return (resposta as List).map((e) => Staff.fromJson(e)).toList();
  }

  /// Devolve as horas livres (formato "HH:MM:SS") para um staff+serviço+dia.
  Future<List<String>> obterSlots({
    required int staffId,
    required int servicoId,
    required DateTime dia,
  }) async {
    final diaFormatado =
        '${dia.year.toString().padLeft(4, '0')}-${dia.month.toString().padLeft(2, '0')}-${dia.day.toString().padLeft(2, '0')}';

    final resposta = await _get(
      '/booking/slots?staff_id=$staffId&servico_id=$servicoId&dia=$diaFormatado',
    );
    return (resposta as List).map((e) => e.toString()).toList();
  }

  Future<Map<String, dynamic>> criarMarcacao({
    required String clienteNome,
    String? clienteEmail,
    String? clienteTelefone,
    required int staffId,
    required int servicoId,
    required DateTime data,
    required String horaInicio, // "HH:MM:SS"
    String? notas,
  }) async {
    final dataFormatada =
        '${data.year.toString().padLeft(4, '0')}-${data.month.toString().padLeft(2, '0')}-${data.day.toString().padLeft(2, '0')}';

    return await _post('/booking/marcacoes', {
      'cliente_nome': clienteNome,
      'cliente_email': clienteEmail,
      'cliente_telefone': clienteTelefone,
      'staff_id': staffId,
      'servico_id': servicoId,
      'data': dataFormatada,
      'hora_inicio': horaInicio,
      'notas': notas,
    });
  }

  // ---------- Helpers HTTP ----------

  // O Render free "adormece" ao fim de 15 min sem pedidos, e demora até
  // ~50s a acordar no pedido seguinte. Damos folga suficiente para isso
  // não parecer um erro de ligação.
  static const Duration _timeout = Duration(seconds: 60);

  Future<dynamic> _get(String caminho) async {
    try {
      final resposta =
          await http.get(Uri.parse('$baseUrl$caminho')).timeout(_timeout);
      return _tratarResposta(resposta);
    } on TimeoutException {
      throw ApiException(
          'O servidor está a demorar a responder (pode estar a "acordar" — tenta novamente daqui a uns segundos).');
    } on Exception catch (_) {
      throw ApiException(
          'Não foi possível ligar ao servidor. Confirma a tua ligação à internet.');
    }
  }

  Future<dynamic> _post(String caminho, Map<String, dynamic> corpo) async {
    try {
      final resposta = await http
          .post(
            Uri.parse('$baseUrl$caminho'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(corpo),
          )
          .timeout(_timeout);
      return _tratarResposta(resposta);
    } on TimeoutException {
      throw ApiException(
          'O servidor está a demorar a responder (pode estar a "acordar" — tenta novamente daqui a uns segundos).');
    } on Exception catch (_) {
      throw ApiException(
          'Não foi possível ligar ao servidor. Confirma a tua ligação à internet.');
    }
  }

  dynamic _tratarResposta(http.Response resposta) {
    if (resposta.statusCode >= 200 && resposta.statusCode < 300) {
      if (resposta.body.isEmpty) return null;
      return jsonDecode(utf8.decode(resposta.bodyBytes));
    }

    String mensagem = 'Ocorreu um erro (${resposta.statusCode}).';
    try {
      final corpo = jsonDecode(utf8.decode(resposta.bodyBytes));
      if (corpo is Map && corpo['detail'] != null) {
        mensagem = corpo['detail'].toString();
      }
    } catch (_) {}
    throw ApiException(mensagem);
  }
}

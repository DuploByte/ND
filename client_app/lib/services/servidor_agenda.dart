import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';

import '../data/agenda_exception.dart';
import '../data/agenda_local.dart';
import '../models/conta_cliente.dart';
import '../models/servico.dart';
import '../models/staff.dart';
import '../services/correio_clinica.dart';
import '../services/definicoes.dart';
import '../services/site_estatico.dart';
import '../site/ambiente.dart';
import '../util/tempo.dart';

class ServidorAgenda {
  ServidorAgenda(this._agenda, {int? porta}) : porta = porta ?? AmbienteSite.porta;

  static const portaPadrao = 8080;

  final int porta;
  final AgendaLocal _agenda;
  HttpServer? _http;

  Future<String?> Function({required String token, required String url})? publicar;
  Future<void> Function()? retirar;
  bool Function()? internetLigada;
  String? Function()? erroPublico;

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
        return _json(lista.map((pessoa) => pessoa.toJsonPublico()).toList());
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
      ..post('/booking/conta', (Request request) async {
        final dados = await _corpo(request);
        final conta = await _agenda.criarConta(
          nome: _texto(dados['nome'], 'nome'),
          email: _texto(dados['email'], 'email'),
          telefone: _texto(dados['telefone'], 'telefone'),
          senha: _texto(dados['senha'], 'palavra-passe'),
        );
        return _json(conta.toJson());
      })
      ..post('/booking/entrar', (Request request) async {
        final dados = await _corpo(request);
        final conta = await _agenda.entrarConta(
          email: _texto(dados['email'], 'email'),
          senha: _texto(dados['senha'], 'palavra-passe'),
        );
        return _json(conta.toJson());
      })
      ..get('/booking/conta', (Request request) async {
        final conta = await _conta(request);
        return _json(conta.toJson());
      })
      ..get('/booking/profissionais', (Request request) async {
        final lista = await _agenda.listarStaff();
        return _json(
          lista.where((pessoa) => pessoa.ativo).map((pessoa) => pessoa.toJsonPublico()).toList(),
        );
      })
      ..get('/booking/marcacoes', (Request request) async {
        final conta = await _conta(request);
        final email = conta.email.toLowerCase();
        final lista = await _agenda.listarMarcacoes();
        final minhas = lista.where((marcacao) => (marcacao.clienteEmail ?? '').toLowerCase() == email);
        return _json(minhas.map((marcacao) => marcacao.toJson()).toList());
      })
      ..post('/booking/marcacoes', (Request request) async {
        final conta = await _conta(request);
        final dados = await _corpo(request);
        final marcacao = await _agenda.criarMarcacao(
          clienteNome: conta.nome,
          clienteEmail: conta.email,
          emailLembrete: _opcional(dados['email_lembrete']),
          clienteTelefone: conta.telefone,
          staffId: _inteiroValor(dados['staff_id'], 'staff_id'),
          servicoId: _inteiroValor(dados['servico_id'], 'servico_id'),
          data: parseDataIso(_texto(dados['data'], 'data')),
          horaInicio: _texto(dados['hora_inicio'], 'hora'),
          notas: _opcional(dados['notas']),
        );
        return _json(marcacao.toJson());
      })
      ..get('/admin/gestores', (Request request) async {
        await _admin(request);
        return _json(await _agenda.listarEmailsGestao());
      })
      ..post('/admin/gestores', (Request request) async {
        await _admin(request);
        final dados = await _corpo(request);
        await _agenda.associarEmailGestao(_texto(dados['email'], 'email'));
        return _json(await _agenda.listarEmailsGestao());
      })
      ..post('/admin/gestores/retirar', (Request request) async {
        await _admin(request);
        final dados = await _corpo(request);
        await _agenda.retirarEmailGestao(_texto(dados['email'], 'email'));
        return _json(await _agenda.listarEmailsGestao());
      })
      ..get('/admin/servicos', (Request request) async {
        await _admin(request);
        final lista = await _agenda.listarServicos();
        return _json(lista.map((servico) => servico.toJson()).toList());
      })
      ..post('/admin/servicos', (Request request) async {
        await _admin(request);
        final dados = await _corpo(request);
        final servico = await _agenda.criarServico(
          nome: _texto(dados['nome'], 'nome'),
          duracaoMinutos: _inteiroValor(dados['duracao_minutos'], 'duração'),
          preco: _preco(dados['preco']),
        );
        return _json(servico.toJson());
      })
      ..put('/admin/servicos/<id>', (Request request, String id) async {
        await _admin(request);
        final dados = await _corpo(request);
        final servico = Servico.fromMap({
          ...dados,
          'id': _id(id),
        });
        await _agenda.atualizarServico(servico);
        return _json({'ok': true});
      })
      ..delete('/admin/servicos/<id>', (Request request, String id) async {
        await _admin(request);
        final aviso = await _agenda.apagarServico(_id(id));
        return _json({'aviso': aviso});
      })
      ..get('/admin/staff', (Request request) async {
        await _admin(request);
        final lista = await _agenda.listarStaff();
        return _json(lista.map((pessoa) => pessoa.toJson()).toList());
      })
      ..post('/admin/staff', (Request request) async {
        await _admin(request);
        final dados = await _corpo(request);
        final pessoa = await _agenda.criarStaff(
          nome: _texto(dados['nome'], 'nome'),
          email: _opcional(dados['email']),
          telefone: _opcional(dados['telefone']),
        );
        return _json(pessoa.toJson());
      })
      ..put('/admin/staff/<id>', (Request request, String id) async {
        await _admin(request);
        final dados = await _corpo(request);
        await _agenda.atualizarStaff(Staff.fromMap({...dados, 'id': _id(id)}));
        return _json({'ok': true});
      })
      ..delete('/admin/staff/<id>', (Request request, String id) async {
        await _admin(request);
        final aviso = await _agenda.apagarStaff(_id(id));
        return _json({'aviso': aviso});
      })
      ..get('/admin/staff/<id>/servicos', (Request request, String id) async {
        await _admin(request);
        return _json(await _agenda.servicosDoStaff(_id(id)));
      })
      ..put('/admin/staff/<id>/servicos', (Request request, String id) async {
        await _admin(request);
        final dados = await _corpo(request);
        final ids = dados['ids'];
        if (ids is! List) throw AgendaException('Lista de serviços inválida.');
        await _agenda.definirServicosDoStaff(
          _id(id),
          ids.map((item) => _inteiroValor(item, 'serviço')).toList(),
        );
        return _json({'ok': true});
      })
      ..get('/admin/staff/<id>/horarios', (Request request, String id) async {
        await _admin(request);
        final lista = await _agenda.listarHorarios(_id(id));
        return _json(lista.map((horario) => horario.toJson()).toList());
      })
      ..post('/admin/horarios', (Request request) async {
        await _admin(request);
        final dados = await _corpo(request);
        final horario = await _agenda.criarHorario(
          staffId: _inteiroValor(dados['staff_id'], 'profissional'),
          diaSemana: _inteiroValor(dados['dia_semana'], 'dia'),
          horaInicio: _texto(dados['hora_inicio'], 'hora de início'),
          horaFim: _texto(dados['hora_fim'], 'hora de fim'),
        );
        return _json(horario.toJson());
      })
      ..delete('/admin/horarios/<id>', (Request request, String id) async {
        await _admin(request);
        await _agenda.apagarHorario(_id(id));
        return _json({'ok': true});
      })
      ..get('/admin/marcacoes', (Request request) async {
        await _admin(request);
        final lista = await _agenda.listarMarcacoes();
        return _json(lista.map((marcacao) => marcacao.toJson()).toList());
      })
      ..post('/admin/marcacoes', (Request request) async {
        await _admin(request);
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
      })
      ..delete('/admin/marcacoes/<id>', (Request request, String id) async {
        await _admin(request);
        await _agenda.cancelarMarcacao(_id(id));
        return _json({'ok': true});
      })
      ..get('/admin/lembretes', (Request request) async {
        await _admin(request);
        final conta = await ContaCorreio.ler();
        return _json({
          'ativos': conta.ativa,
          'horas': conta.horas,
          'email': conta.email ?? '',
          'servico': conta.servico,
          'host': conta.host ?? '',
          'porta': conta.porta,
          'tem_senha': conta.senha != null,
        });
      })
      ..put('/admin/lembretes', (Request request) async {
        await _admin(request);
        final dados = await _corpo(request);
        await Definicoes.guardarLembretes(
          ativos: dados['ativos'] == true,
          horas: _inteiroValor(dados['horas'], 'horas'),
          email: _opcional(dados['email']) ?? '',
          senha: _opcional(dados['senha']),
          servico: _opcional(dados['servico']) ?? 'gmail',
          host: _opcional(dados['host']) ?? '',
          porta: _inteiroValor(dados['porta'], 'porta'),
        );
        await _agenda.reporFalhasLembrete();
        return _json({'ok': true});
      })
      ..post('/admin/lembretes/teste', (Request request) async {
        await _admin(request);
        final conta = await ContaCorreio.ler();
        if (!conta.pronta || conta.email == null) {
          throw AgendaException('Preenche o email da clínica e a palavra-passe.');
        }
        try {
          await enviarEmailClinica(
            conta: conta,
            destino: conta.email!,
            assunto: 'Teste da Nature Derme',
            texto: 'Se estás a ler isto, o email da clínica está a funcionar.',
          );
        } catch (erro) {
          throw AgendaException(erroDeEnvio(erro));
        }
        return _json({'ok': true});
      })
      ..get('/admin/publico', (Request request) async {
        await _admin(request);
        if (AmbienteSite.ativo) {
          return _json({
            'modo': 'servidor',
            'ligado': true,
            'url': AmbienteSite.urlPublica ?? await Definicoes.url() ?? '',
            'token': '',
            'erro': null,
          });
        }
        return _json({
          'modo': 'pc',
          'ligado': internetLigada?.call() ?? false,
          'url': await Definicoes.url() ?? '',
          'token': await Definicoes.tokenNgrok() ?? '',
          'erro': erroPublico?.call(),
        });
      })
      ..post('/admin/publico', (Request request) async {
        await _admin(request);
        if (AmbienteSite.ativo) {
          return _json({
            'modo': 'servidor',
            'ligado': true,
            'url': AmbienteSite.urlPublica ?? '',
            'token': '',
            'erro': null,
          });
        }
        final dados = await _corpo(request);
        final ligar = dados['ligar'] == true;
        if (!ligar) {
          await retirar?.call();
          return _json({
            'modo': 'pc',
            'ligado': false,
            'url': _opcional(dados['url']) ?? '',
            'token': _opcional(dados['token']) ?? '',
            'erro': null,
          });
        }
        final token = _texto(dados['token'], 'token');
        final url = _texto(dados['url'], 'endereço');
        final publicarAgora = publicar;
        if (publicarAgora == null) {
          throw AgendaException('O site corre no servidor. Não uses ngrok neste modo.');
        }
        final erro = await publicarAgora(token: token, url: url);
        return _json({
          'modo': 'pc',
          'ligado': erro == null,
          'url': url,
          'token': token,
          'erro': erro,
        });
      });

    try {
      _http = await shelf_io.serve(_entrada(router.call), InternetAddress.anyIPv4, porta);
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

  Future<ContaCliente> _conta(Request request) async {
    final token = _bearer(request);
    if (token == null) {
      throw AgendaException('Entra na conta para marcar.', estadoHttp: 401);
    }
    final conta = await _agenda.contaPorToken(token);
    if (conta == null) {
      throw AgendaException('A sessão expirou. Entra outra vez.', estadoHttp: 401);
    }
    return conta;
  }

  Handler _entrada(Handler api) {
    final protegida = _tratar(api);
    return (Request request) {
      if (pedidoDeApi(request.url.path)) return protegida(request);
      return servirSite(request);
    };
  }

  Future<void> _admin(Request request) async {
    final token = _bearer(request);
    if (token == null) {
      throw AgendaException('Entra na conta para gerir.', estadoHttp: 401);
    }
    final conta = await _agenda.contaPorToken(token);
    if (conta == null) {
      throw AgendaException('A sessão expirou. Entra outra vez.', estadoHttp: 401);
    }
    if (!conta.gestor) {
      throw AgendaException('Esta conta não está associada à gestão.', estadoHttp: 403);
    }
  }

  String? _bearer(Request request) {
    final valor = request.headers['authorization'];
    if (valor == null || !valor.startsWith('Bearer ')) return null;
    final token = valor.substring(7).trim();
    return token.isEmpty ? null : token;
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

int _id(String valor) {
  final numero = int.tryParse(valor);
  if (numero == null) throw AgendaException('Identificador inválido.');
  return numero;
}

double? _preco(Object? valor) {
  if (valor == null) return null;
  if (valor is num) return valor.toDouble();
  if (valor is String && valor.trim().isEmpty) return null;
  if (valor is String) {
    final numero = double.tryParse(valor.replaceAll(',', '.'));
    if (numero == null) throw AgendaException('Preço inválido.');
    return numero;
  }
  throw AgendaException('Preço inválido.');
}

import 'package:client_app/data/agenda_exception.dart';
import 'package:client_app/data/agenda_local.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:client_app/data/agenda_repository.dart';

Future<AgendaRepository> _agenda() async {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  final db = await openDatabase(
    inMemoryDatabasePath,
    version: 1,
    singleInstance: false,
    onConfigure: (db) async {
      await db.execute('PRAGMA foreign_keys = ON');
    },
    onCreate: (db, version) => AgendaLocal.criarSchema(db),
  );
  return AgendaLocal(db);
}

DateTime _proximaSegunda() {
  var dia = DateTime.now().add(const Duration(days: 1));
  while (dia.weekday != DateTime.monday) {
    dia = dia.add(const Duration(days: 1));
  }
  return DateTime(dia.year, dia.month, dia.day);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('marcar ocupa o slot e cancelar liberta-o', () async {
    final agenda = await _agenda();
    final ana = await agenda.criarStaff(nome: 'Ana');
    final limpeza = await agenda.criarServico(
      nome: 'Limpeza',
      duracaoMinutos: 60,
      preco: 35,
    );
    await agenda.definirServicosDoStaff(ana.id, [limpeza.id]);
    await agenda.criarHorario(
      staffId: ana.id,
      diaSemana: 0,
      horaInicio: '09:00',
      horaFim: '12:00',
    );

    final dia = _proximaSegunda();
    final livres = await agenda.obterSlots(
      staffId: ana.id,
      servicoId: limpeza.id,
      dia: dia,
    );
    expect(livres.first, '09:00:00');
    expect(livres, contains('09:05:00'));
    expect(livres.last, '11:00:00');

    final marcacao = await agenda.criarMarcacao(
      clienteNome: 'Rita',
      clienteTelefone: '912345678',
      clienteEmail: 'rita@example.com',
      staffId: ana.id,
      servicoId: limpeza.id,
      data: dia,
      horaInicio: '10:00',
    );
    expect(marcacao.horaInicio, '10:00:00');
    expect(marcacao.horaFim, '11:00:00');
    expect(marcacao.staffNome, 'Ana');
    expect(marcacao.clienteEmail, 'rita@example.com');
    expect(marcacao.emailLembrete, 'rita@example.com');

    expect(
      () => agenda.criarMarcacao(
        clienteNome: 'Inês',
        clienteTelefone: '913333333',
        clienteEmail: 'ines@example.com',
        staffId: ana.id,
        servicoId: limpeza.id,
        data: dia,
        horaInicio: '09:30',
      ),
      throwsA(isA<AgendaException>()),
    );

    expect(
      () => agenda.criarMarcacao(
        clienteNome: 'Inês',
        clienteTelefone: '913333333',
        clienteEmail: 'ines@example.com',
        staffId: ana.id,
        servicoId: limpeza.id,
        data: dia,
        horaInicio: '10:00',
      ),
      throwsA(isA<AgendaException>()),
    );

    final ocupados = await agenda.obterSlots(
      staffId: ana.id,
      servicoId: limpeza.id,
      dia: dia,
    );
    expect(ocupados, contains('09:00:00'));
    expect(ocupados, contains('09:55:00'));
    expect(ocupados, contains('11:00:00'));
    expect(ocupados, isNot(contains('10:00:00')));
    expect(ocupados, isNot(contains('10:55:00')));

    await agenda.cancelarMarcacao(marcacao.id);
    final outraVez = await agenda.obterSlots(
      staffId: ana.id,
      servicoId: limpeza.id,
      dia: dia,
    );
    expect(outraVez, contains('10:00:00'));
    expect(outraVez.first, '09:00:00');
    expect(outraVez.last, '11:00:00');
  });

  test('o lembrete pode ir para outro email sem mudar o da conta', () async {
    final agenda = await _agenda();
    final ana = await agenda.criarStaff(nome: 'Ana');
    final limpeza = await agenda.criarServico(nome: 'Limpeza', duracaoMinutos: 60);
    await agenda.definirServicosDoStaff(ana.id, [limpeza.id]);
    await agenda.criarHorario(
      staffId: ana.id,
      diaSemana: 0,
      horaInicio: '09:00',
      horaFim: '12:00',
    );

    final marcacao = await agenda.criarMarcacao(
      clienteNome: 'Rita',
      clienteTelefone: '912345678',
      clienteEmail: 'rita@example.com',
      emailLembrete: 'outro@example.com',
      staffId: ana.id,
      servicoId: limpeza.id,
      data: _proximaSegunda(),
      horaInicio: '09:00',
    );
    expect(marcacao.clienteEmail, 'rita@example.com');
    expect(marcacao.emailLembrete, 'outro@example.com');
  });

  test('a marcação exige nome, telefone e email', () async {
    final agenda = await _agenda();
    final ana = await agenda.criarStaff(nome: 'Ana');
    final limpeza = await agenda.criarServico(nome: 'Limpeza', duracaoMinutos: 60);
    await agenda.definirServicosDoStaff(ana.id, [limpeza.id]);
    await agenda.criarHorario(
      staffId: ana.id,
      diaSemana: 0,
      horaInicio: '09:00',
      horaFim: '12:00',
    );

    expect(
      () => agenda.criarMarcacao(
        clienteNome: 'Rita',
        clienteTelefone: '912345678',
        staffId: ana.id,
        servicoId: limpeza.id,
        data: _proximaSegunda(),
        horaInicio: '09:00',
      ),
      throwsA(isA<AgendaException>()),
    );
  });

  test('profissional com marcações fica inativo em vez de ser apagado', () async {
    final agenda = await _agenda();
    final ana = await agenda.criarStaff(nome: 'Ana');
    final limpeza = await agenda.criarServico(nome: 'Limpeza', duracaoMinutos: 60);
    await agenda.definirServicosDoStaff(ana.id, [limpeza.id]);
    await agenda.criarHorario(
      staffId: ana.id,
      diaSemana: 0,
      horaInicio: '09:00',
      horaFim: '12:00',
    );
    await agenda.criarMarcacao(
      clienteNome: 'Rita',
      clienteTelefone: '912345678',
      clienteEmail: 'rita@example.com',
      staffId: ana.id,
      servicoId: limpeza.id,
      data: _proximaSegunda(),
      horaInicio: '09:00',
    );

    final aviso = await agenda.apagarStaff(ana.id);
    expect(aviso, isNotNull);
    final staff = await agenda.listarStaff();
    expect(staff.single.ativo, isFalse);
  });

  test('a conta fica ligada ao email da sessão', () async {
    final agenda = await _agenda() as AgendaLocal;
    final conta = await agenda.criarConta(
      nome: 'Rita',
      email: 'Rita@Example.com',
      telefone: '912345678',
      senha: 'segredo',
    );
    expect(conta.email, 'rita@example.com');
    expect(conta.token, isNotNull);

    final atual = await agenda.contaPorToken(conta.token!);
    expect(atual?.nome, 'Rita');
    expect(atual?.email, 'rita@example.com');

    expect(
      () => agenda.criarConta(
        nome: 'Outra',
        email: 'rita@example.com',
        telefone: '913333333',
        senha: 'segredo',
      ),
      throwsA(isA<AgendaException>()),
    );
    expect(
      () => agenda.entrarConta(email: 'rita@example.com', senha: 'errada'),
      throwsA(isA<AgendaException>()),
    );

    final entrada = await agenda.entrarConta(email: 'rita@example.com', senha: 'segredo');
    expect(entrada.id, conta.id);
    expect(entrada.email, 'rita@example.com');
    expect(entrada.gestor, isFalse);

    await agenda.associarEmailGestao('dona@example.com');
    final dona = await agenda.criarConta(
      nome: 'Dona',
      email: 'Dona@Example.com',
      telefone: '914444444',
      senha: 'segredo',
    );
    expect(dona.gestor, isTrue);
    final outra = await agenda.entrarConta(email: 'rita@example.com', senha: 'segredo');
    expect(outra.gestor, isFalse);
  });
}

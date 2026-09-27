import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/horario.dart';
import '../models/marcacao.dart';
import '../models/servico.dart';
import '../models/staff.dart';
import '../util/telefone.dart';
import '../util/tempo.dart';
import 'agenda_exception.dart';
import 'agenda_repository.dart';
import 'slots.dart';

class AgendaLocal implements AgendaRepository {
  AgendaLocal(this._db);

  final Database _db;

  static Future<AgendaLocal> abrir() async {
    final pasta = await getApplicationSupportDirectory();
    final caminho = p.join(pasta.path, 'nd.db');
    final db = await openDatabase(
      caminho,
      version: 1,
      onConfigure: _ligarChaves,
      onCreate: (db, version) => criarSchema(db),
    );
    return AgendaLocal(db);
  }

  static Future<void> _ligarChaves(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  static Future<void> criarSchema(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE staff (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        email TEXT,
        telefone TEXT,
        ativo INTEGER NOT NULL DEFAULT 1
      )
    ''');
    await db.execute('''
      CREATE TABLE servicos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        duracao_minutos INTEGER NOT NULL,
        preco REAL,
        ativo INTEGER NOT NULL DEFAULT 1
      )
    ''');
    await db.execute('''
      CREATE TABLE staff_servicos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        staff_id INTEGER NOT NULL,
        servico_id INTEGER NOT NULL,
        UNIQUE(staff_id, servico_id),
        FOREIGN KEY (staff_id) REFERENCES staff(id) ON DELETE CASCADE,
        FOREIGN KEY (servico_id) REFERENCES servicos(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE horarios (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        staff_id INTEGER NOT NULL,
        dia_semana INTEGER NOT NULL,
        hora_inicio TEXT NOT NULL,
        hora_fim TEXT NOT NULL,
        FOREIGN KEY (staff_id) REFERENCES staff(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE marcacoes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cliente_nome TEXT NOT NULL,
        cliente_email TEXT,
        cliente_telefone TEXT,
        staff_id INTEGER NOT NULL,
        servico_id INTEGER NOT NULL,
        data TEXT NOT NULL,
        hora_inicio TEXT NOT NULL,
        hora_fim TEXT NOT NULL,
        estado TEXT NOT NULL DEFAULT 'confirmada',
        notas TEXT,
        criada_em TEXT NOT NULL,
        FOREIGN KEY (staff_id) REFERENCES staff(id),
        FOREIGN KEY (servico_id) REFERENCES servicos(id)
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_marcacoes_staff_data ON marcacoes(staff_id, data)',
    );
  }

  @override
  Future<List<Servico>> listarServicos() async {
    final linhas = await _db.query('servicos', orderBy: 'nome COLLATE NOCASE');
    return linhas.map((linha) => Servico.fromMap(_mapa(linha))).toList();
  }

  @override
  Future<List<Servico>> listarServicosAtivos() async {
    final linhas = await _db.query(
      'servicos',
      where: 'ativo = 1',
      orderBy: 'nome COLLATE NOCASE',
    );
    return linhas.map((linha) => Servico.fromMap(_mapa(linha))).toList();
  }

  @override
  Future<Servico> criarServico({
    required String nome,
    required int duracaoMinutos,
    double? preco,
  }) async {
    final nomeLimpo = _validarNome(nome);
    _validarDuracao(duracaoMinutos);
    final id = await _db.insert('servicos', {
      'nome': nomeLimpo,
      'duracao_minutos': duracaoMinutos,
      'preco': preco,
      'ativo': 1,
    });
    return Servico(
      id: id,
      nome: nomeLimpo,
      duracaoMinutos: duracaoMinutos,
      preco: preco,
    );
  }

  @override
  Future<void> atualizarServico(Servico servico) async {
    final nomeLimpo = _validarNome(servico.nome);
    _validarDuracao(servico.duracaoMinutos);
    await _exigirServico(_db, servico.id);
    await _db.update(
      'servicos',
      {
        'nome': nomeLimpo,
        'duracao_minutos': servico.duracaoMinutos,
        'preco': servico.preco,
        'ativo': servico.ativo ? 1 : 0,
      },
      where: 'id = ?',
      whereArgs: [servico.id],
    );
  }

  @override
  Future<String?> apagarServico(int id) async {
    await _exigirServico(_db, id);
    final contagem = await _contar(
      'SELECT COUNT(*) FROM marcacoes WHERE servico_id = ?',
      [id],
    );
    if (contagem > 0) {
      await _db.update(
        'servicos',
        {'ativo': 0},
        where: 'id = ?',
        whereArgs: [id],
      );
      return 'Este serviço tem marcações, por isso ficou inativo.';
    }
    await _db.delete('servicos', where: 'id = ?', whereArgs: [id]);
    return null;
  }

  @override
  Future<List<Staff>> listarStaff() async {
    final linhas = await _db.query('staff', orderBy: 'nome COLLATE NOCASE');
    return linhas.map((linha) => Staff.fromMap(_mapa(linha))).toList();
  }

  @override
  Future<List<Staff>> listarStaffDoServico(int servicoId) async {
    await _exigirServico(_db, servicoId);
    final linhas = await _db.rawQuery(
      '''
      SELECT s.* FROM staff s
      JOIN staff_servicos ss ON ss.staff_id = s.id
      WHERE ss.servico_id = ? AND s.ativo = 1
      ORDER BY s.nome COLLATE NOCASE
      ''',
      [servicoId],
    );
    return linhas.map((linha) => Staff.fromMap(_mapa(linha))).toList();
  }

  @override
  Future<Staff> criarStaff({
    required String nome,
    String? email,
    String? telefone,
  }) async {
    final nomeLimpo = _validarNome(nome);
    final id = await _db.insert('staff', {
      'nome': nomeLimpo,
      'email': _vazioComoNulo(email),
      'telefone': _vazioComoNulo(telefone),
      'ativo': 1,
    });
    return Staff(
      id: id,
      nome: nomeLimpo,
      email: _vazioComoNulo(email),
      telefone: _vazioComoNulo(telefone),
    );
  }

  @override
  Future<void> atualizarStaff(Staff staff) async {
    final nomeLimpo = _validarNome(staff.nome);
    await _exigirStaff(_db, staff.id);
    await _db.update(
      'staff',
      {
        'nome': nomeLimpo,
        'email': _vazioComoNulo(staff.email),
        'telefone': _vazioComoNulo(staff.telefone),
        'ativo': staff.ativo ? 1 : 0,
      },
      where: 'id = ?',
      whereArgs: [staff.id],
    );
  }

  @override
  Future<String?> apagarStaff(int id) async {
    await _exigirStaff(_db, id);
    final contagem = await _contar(
      'SELECT COUNT(*) FROM marcacoes WHERE staff_id = ?',
      [id],
    );
    if (contagem > 0) {
      await _db.update('staff', {'ativo': 0}, where: 'id = ?', whereArgs: [id]);
      return 'Este profissional tem marcações, por isso ficou inativo.';
    }
    await _db.delete('staff', where: 'id = ?', whereArgs: [id]);
    return null;
  }

  @override
  Future<List<int>> servicosDoStaff(int staffId) async {
    await _exigirStaff(_db, staffId);
    final linhas = await _db.query(
      'staff_servicos',
      columns: ['servico_id'],
      where: 'staff_id = ?',
      whereArgs: [staffId],
    );
    return linhas.map((linha) => linha['servico_id'] as int).toList();
  }

  @override
  Future<void> definirServicosDoStaff(int staffId, List<int> servicoIds) async {
    await _exigirStaff(_db, staffId);
    final unicos = servicoIds.toSet().toList();
    await _db.transaction((txn) async {
      for (final servicoId in unicos) {
        await _exigirServico(txn, servicoId);
      }
      await txn.delete(
        'staff_servicos',
        where: 'staff_id = ?',
        whereArgs: [staffId],
      );
      for (final servicoId in unicos) {
        await txn.insert('staff_servicos', {
          'staff_id': staffId,
          'servico_id': servicoId,
        });
      }
    });
  }

  @override
  Future<List<Horario>> listarHorarios(int staffId) async {
    await _exigirStaff(_db, staffId);
    final linhas = await _db.query(
      'horarios',
      where: 'staff_id = ?',
      whereArgs: [staffId],
      orderBy: 'dia_semana, hora_inicio',
    );
    return linhas.map((linha) => Horario.fromMap(_mapa(linha))).toList();
  }

  @override
  Future<Horario> criarHorario({
    required int staffId,
    required int diaSemana,
    required String horaInicio,
    required String horaFim,
  }) async {
    await _exigirStaff(_db, staffId);
    if (diaSemana < 0 || diaSemana > 6) {
      throw AgendaException('Dia da semana inválido.');
    }
    final inicio = minutosDeHora(horaInicio);
    final fim = minutosDeHora(horaFim);
    if (fim <= inicio) {
      throw AgendaException('A hora de fim tem de ser depois da hora de início.');
    }
    final id = await _db.insert('horarios', {
      'staff_id': staffId,
      'dia_semana': diaSemana,
      'hora_inicio': horaDeMinutos(inicio),
      'hora_fim': horaDeMinutos(fim),
    });
    return Horario(
      id: id,
      staffId: staffId,
      diaSemana: diaSemana,
      horaInicio: horaDeMinutos(inicio),
      horaFim: horaDeMinutos(fim),
    );
  }

  @override
  Future<void> apagarHorario(int id) async {
    final apagados = await _db.delete(
      'horarios',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (apagados == 0) {
      throw AgendaException('Horário não encontrado.', estadoHttp: 404);
    }
  }

  @override
  Future<List<String>> obterSlots({
    required int staffId,
    required int servicoId,
    required DateTime dia,
  }) {
    return _slots(_db, staffId: staffId, servicoId: servicoId, dia: dia);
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
    final nome = _validarNome(clienteNome);
    final email = _validarEmail(clienteEmail);
    final telefone = _validarTelefone(clienteTelefone);
    final hora = horaDeMinutos(minutosDeHora(horaInicio));
    return _db.transaction((txn) async {
      final slots = await _slots(
        txn,
        staffId: staffId,
        servicoId: servicoId,
        dia: data,
      );
      if (!slots.contains(hora)) {
        throw AgendaException(
          'Este horário deixou de estar disponível. Escolhe outro.',
          estadoHttp: 409,
        );
      }
      final servico = await _exigirServico(txn, servicoId);
      final fim = horaDeMinutos(minutosDeHora(hora) + servico.duracaoMinutos);
      final cruzamentos = await txn.query(
        'marcacoes',
        where: 'staff_id = ? AND data = ? AND estado != ? AND hora_inicio < ? AND hora_fim > ?',
        whereArgs: [staffId, dataIso(soData(data)), 'cancelada', fim, hora],
      );
      if (cruzamentos.isNotEmpty) {
        throw AgendaException(
          'Este horário iria cruzar outra marcação. Escolhe uma hora que acabe antes dela.',
          estadoHttp: 409,
        );
      }
      final id = await txn.insert('marcacoes', {
        'cliente_nome': nome,
        'cliente_email': email,
        'cliente_telefone': telefone,
        'staff_id': staffId,
        'servico_id': servicoId,
        'data': dataIso(soData(data)),
        'hora_inicio': hora,
        'hora_fim': fim,
        'estado': 'confirmada',
        'notas': _vazioComoNulo(notas),
        'criada_em': DateTime.now().toIso8601String(),
      });
      return _marcacaoPorId(txn, id);
    });
  }

  @override
  Future<List<Marcacao>> listarMarcacoes() async {
    final linhas = await _db.rawQuery('''
      SELECT m.id, m.cliente_nome, m.cliente_email, m.cliente_telefone,
             m.staff_id, m.servico_id, m.data, m.hora_inicio, m.hora_fim,
             m.estado, m.notas,
             s.nome AS staff_nome, sv.nome AS servico_nome, sv.duracao_minutos
      FROM marcacoes m
      JOIN staff s ON s.id = m.staff_id
      JOIN servicos sv ON sv.id = m.servico_id
      ORDER BY m.data, m.hora_inicio
    ''');
    return linhas.map((linha) => Marcacao.fromMap(_mapa(linha))).toList();
  }

  @override
  Future<void> cancelarMarcacao(int id) async {
    await _marcacaoPorId(_db, id);
    await _db.update(
      'marcacoes',
      {'estado': 'cancelada'},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<String>> _slots(
    DatabaseExecutor db, {
    required int staffId,
    required int servicoId,
    required DateTime dia,
  }) async {
    final diaLocal = soData(dia);
    final hoje = soData(DateTime.now());
    if (diaLocal.isBefore(hoje)) {
      throw AgendaException('Não é possível marcar em dias passados.');
    }

    final staff = await _exigirStaff(db, staffId);
    final servico = await _exigirServico(db, servicoId);
    if (!staff.ativo || !servico.ativo) {
      throw AgendaException('Este horário não está disponível.');
    }

    final ligacao = await db.query(
      'staff_servicos',
      where: 'staff_id = ? AND servico_id = ?',
      whereArgs: [staffId, servicoId],
    );
    if (ligacao.isEmpty) {
      throw AgendaException('Este profissional não faz este serviço.');
    }

    final horarios = await db.query(
      'horarios',
      where: 'staff_id = ?',
      whereArgs: [staffId],
    );
    final marcacoes = await db.query(
      'marcacoes',
      where: 'staff_id = ? AND data = ? AND estado != ?',
      whereArgs: [staffId, dataIso(diaLocal), 'cancelada'],
    );

    return calcularSlotsLivres(
      duracaoMinutos: servico.duracaoMinutos,
      dia: diaLocal,
      agora: DateTime.now(),
      blocos: horarios.map((linha) {
        final mapa = _mapa(linha);
        return BlocoTrabalho(
          diaSemana: mapa['dia_semana'] as int,
          inicioMinutos: minutosDeHora(mapa['hora_inicio'] as String),
          fimMinutos: minutosDeHora(mapa['hora_fim'] as String),
        );
      }).toList(),
      ocupados: marcacoes.map((linha) {
        final mapa = _mapa(linha);
        return IntervaloOcupado(
          inicioMinutos: minutosDeHora(mapa['hora_inicio'] as String),
          fimMinutos: minutosDeHora(mapa['hora_fim'] as String),
        );
      }).toList(),
    );
  }

  Future<Marcacao> _marcacaoPorId(DatabaseExecutor db, int id) async {
    final linhas = await db.rawQuery(
      '''
      SELECT m.id, m.cliente_nome, m.cliente_email, m.cliente_telefone,
             m.staff_id, m.servico_id, m.data, m.hora_inicio, m.hora_fim,
             m.estado, m.notas,
             s.nome AS staff_nome, sv.nome AS servico_nome, sv.duracao_minutos
      FROM marcacoes m
      JOIN staff s ON s.id = m.staff_id
      JOIN servicos sv ON sv.id = m.servico_id
      WHERE m.id = ?
      ''',
      [id],
    );
    if (linhas.isEmpty) {
      throw AgendaException('Marcação não encontrada.', estadoHttp: 404);
    }
    return Marcacao.fromMap(_mapa(linhas.first));
  }

  Future<Staff> _exigirStaff(DatabaseExecutor db, int id) async {
    final linhas = await db.query('staff', where: 'id = ?', whereArgs: [id]);
    if (linhas.isEmpty) {
      throw AgendaException('Profissional não encontrado.', estadoHttp: 404);
    }
    return Staff.fromMap(_mapa(linhas.first));
  }

  Future<Servico> _exigirServico(DatabaseExecutor db, int id) async {
    final linhas = await db.query('servicos', where: 'id = ?', whereArgs: [id]);
    if (linhas.isEmpty) {
      throw AgendaException('Serviço não encontrado.', estadoHttp: 404);
    }
    return Servico.fromMap(_mapa(linhas.first));
  }

  Future<int> _contar(String sql, List<Object?> args) async {
    final valor = Sqflite.firstIntValue(await _db.rawQuery(sql, args));
    return valor ?? 0;
  }

  String _validarEmail(String? email) {
    final limpo = email?.trim() ?? '';
    final partes = limpo.split('@');
    if (partes.length != 2 || partes[0].isEmpty || !partes[1].contains('.')) {
      throw AgendaException('Indica um email válido.');
    }
    return limpo;
  }

  String _validarTelefone(String? telefone) {
    final limpo = telefone?.trim() ?? '';
    if (numeroWhatsapp(limpo) == null) {
      throw AgendaException('Indica um número de telefone válido.');
    }
    return limpo;
  }

  String _validarNome(String nome) {
    final limpo = nome.trim();
    if (limpo.isEmpty) {
      throw AgendaException('Preenche o nome.');
    }
    return limpo;
  }

  void _validarDuracao(int duracaoMinutos) {
    if (duracaoMinutos <= 0) {
      throw AgendaException('A duração tem de ser maior que zero.');
    }
    if (duracaoMinutos > 12 * 60) {
      throw AgendaException('A duração máxima é de 12 horas.');
    }
  }

  String? _vazioComoNulo(String? valor) {
    if (valor == null) return null;
    final limpo = valor.trim();
    return limpo.isEmpty ? null : limpo;
  }

  Map<String, dynamic> _mapa(Map<String, Object?> linha) {
    return Map<String, dynamic>.from(linha);
  }
}

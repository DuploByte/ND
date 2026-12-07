import '../models/horario.dart';
import '../models/marcacao.dart';
import '../models/servico.dart';
import '../models/staff.dart';

abstract class AgendaRepository {
  Future<List<Servico>> listarServicos();
  Future<List<Servico>> listarServicosAtivos();
  Future<Servico> criarServico({
    required String nome,
    required int duracaoMinutos,
    double? preco,
  });
  Future<void> atualizarServico(Servico servico);
  Future<String?> apagarServico(int id);

  Future<List<Staff>> listarStaff();
  Future<List<Staff>> listarStaffDoServico(int servicoId);
  Future<Staff> criarStaff({
    required String nome,
    String? email,
    String? telefone,
  });
  Future<void> atualizarStaff(Staff staff);
  Future<String?> apagarStaff(int id);

  Future<List<int>> servicosDoStaff(int staffId);
  Future<void> definirServicosDoStaff(int staffId, List<int> servicoIds);

  Future<List<Horario>> listarHorarios(int staffId);
  Future<Horario> criarHorario({
    required int staffId,
    required int diaSemana,
    required String horaInicio,
    required String horaFim,
  });
  Future<void> apagarHorario(int id);

  Future<List<String>> obterSlots({
    required int staffId,
    required int servicoId,
    required DateTime dia,
  });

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
  });

  Future<List<Marcacao>> listarMarcacoes();
  Future<void> cancelarMarcacao(int id);
}

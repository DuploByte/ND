import '../util/tempo.dart';

class Marcacao {
  const Marcacao({
    required this.id,
    required this.clienteNome,
    this.clienteEmail,
    this.emailLembrete,
    this.clienteTelefone,
    required this.staffId,
    required this.servicoId,
    required this.staffNome,
    required this.servicoNome,
    required this.duracaoMinutos,
    required this.data,
    required this.horaInicio,
    required this.horaFim,
    required this.estado,
    this.notas,
    this.lembreteEnviado = false,
  });

  final int id;
  final String clienteNome;
  final String? clienteEmail;
  final String? emailLembrete;
  final String? clienteTelefone;
  final int staffId;
  final int servicoId;
  final String staffNome;
  final String servicoNome;
  final int duracaoMinutos;
  final DateTime data;
  final String horaInicio;
  final String horaFim;
  final String estado;
  final String? notas;
  final bool lembreteEnviado;

  String get horaInicioCurta =>
      horaInicio.length >= 5 ? horaInicio.substring(0, 5) : horaInicio;

  bool get cancelada => estado == 'cancelada';

  factory Marcacao.fromMap(Map<String, dynamic> map) {
    return Marcacao(
      id: map['id'] as int,
      clienteNome: map['cliente_nome'] as String,
      clienteEmail: _texto(map['cliente_email']),
      emailLembrete: _texto(map['email_lembrete']),
      clienteTelefone: _texto(map['cliente_telefone']),
      staffId: map['staff_id'] as int,
      servicoId: map['servico_id'] as int,
      staffNome: map['staff_nome'] as String? ?? '',
      servicoNome: map['servico_nome'] as String? ?? '',
      duracaoMinutos: map['duracao_minutos'] as int? ?? 0,
      data: parseDataIso(map['data'] as String),
      horaInicio: map['hora_inicio'] as String,
      horaFim: map['hora_fim'] as String,
      estado: map['estado'] as String? ?? 'confirmada',
      notas: _texto(map['notas']),
      lembreteEnviado: map['lembrete_enviado'] == 1 || map['lembrete_enviado'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'cliente_nome': clienteNome,
        'cliente_email': clienteEmail,
        'email_lembrete': emailLembrete,
        'cliente_telefone': clienteTelefone,
        'staff_id': staffId,
        'servico_id': servicoId,
        'staff_nome': staffNome,
        'servico_nome': servicoNome,
        'duracao_minutos': duracaoMinutos,
        'data': dataIso(data),
        'hora_inicio': horaInicio,
        'hora_fim': horaFim,
        'estado': estado,
        'notas': notas,
        'lembrete_enviado': lembreteEnviado,
      };
}

String? _texto(Object? valor) {
  if (valor is! String) return null;
  final limpo = valor.trim();
  return limpo.isEmpty ? null : limpo;
}

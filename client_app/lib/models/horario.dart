class Horario {
  const Horario({
    required this.id,
    required this.staffId,
    required this.diaSemana,
    required this.horaInicio,
    required this.horaFim,
  });

  final int id;
  final int staffId;

  /// 0 = segunda ... 6 = domingo.
  final int diaSemana;
  final String horaInicio;
  final String horaFim;

  factory Horario.fromMap(Map<String, dynamic> map) {
    return Horario(
      id: map['id'] as int,
      staffId: map['staff_id'] as int,
      diaSemana: map['dia_semana'] as int,
      horaInicio: map['hora_inicio'] as String,
      horaFim: map['hora_fim'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'staff_id': staffId,
        'dia_semana': diaSemana,
        'hora_inicio': horaInicio,
        'hora_fim': horaFim,
      };
}

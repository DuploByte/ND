import '../util/tempo.dart';

class BlocoTrabalho {
  const BlocoTrabalho({
    required this.diaSemana,
    required this.inicioMinutos,
    required this.fimMinutos,
  });

  /// 0 = segunda ... 6 = domingo.
  final int diaSemana;
  final int inicioMinutos;
  final int fimMinutos;
}

class IntervaloOcupado {
  const IntervaloOcupado({
    required this.inicioMinutos,
    required this.fimMinutos,
  });

  final int inicioMinutos;
  final int fimMinutos;
}

/// Horários de início ainda livres, no formato HH:MM:SS.
/// Os slots avançam pela duração do serviço, alinhados ao início de cada bloco.
List<String> calcularSlotsLivres({
  required int duracaoMinutos,
  required DateTime dia,
  required List<BlocoTrabalho> blocos,
  required List<IntervaloOcupado> ocupados,
  required DateTime agora,
}) {
  if (duracaoMinutos <= 0) return [];

  final diaLocal = soData(dia);
  final diaSemana = diaLocal.weekday - 1;
  final doDia = blocos.where((bloco) => bloco.diaSemana == diaSemana).toList()
    ..sort((a, b) => a.inicioMinutos.compareTo(b.inicioMinutos));

  final livres = <String>[];
  for (final bloco in doDia) {
    var cursor = bloco.inicioMinutos;
    while (cursor + duracaoMinutos <= bloco.fimMinutos) {
      final fimCandidato = cursor + duracaoMinutos;
      final inicio = DateTime(
        diaLocal.year,
        diaLocal.month,
        diaLocal.day,
        cursor ~/ 60,
        cursor % 60,
      );
      final sobrepoe = ocupados.any(
        (ocupado) => cursor < ocupado.fimMinutos && fimCandidato > ocupado.inicioMinutos,
      );
      if (!inicio.isBefore(agora) && !sobrepoe) {
        final hora = horaDeMinutos(cursor);
        if (!livres.contains(hora)) livres.add(hora);
      }
      cursor += duracaoMinutos;
    }
  }
  return livres;
}

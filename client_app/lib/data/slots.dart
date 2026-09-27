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

/// Minutos entre cada hora que se pode escolher. Mudar para 10 se a grelha de 5 ficar apertada.
const int passoMarcacaoMinutos = 5;

/// Horários de início ainda livres, no formato HH:MM:SS.
/// A grelha avança de [passoMinutos] em [passoMinutos]. Fecha só as horas que
/// caem dentro de uma marcação já feita. A gravação é que recusa um início
/// cujo serviço atravessasse essa marcação.
List<String> calcularSlotsLivres({
  required int duracaoMinutos,
  required DateTime dia,
  required List<BlocoTrabalho> blocos,
  required List<IntervaloOcupado> ocupados,
  required DateTime agora,
  int passoMinutos = passoMarcacaoMinutos,
}) {
  if (duracaoMinutos <= 0 || passoMinutos <= 0) return [];

  final diaLocal = soData(dia);
  final diaSemana = diaLocal.weekday - 1;
  final doDia = blocos.where((bloco) => bloco.diaSemana == diaSemana).toList()
    ..sort((a, b) => a.inicioMinutos.compareTo(b.inicioMinutos));

  final livres = <String>[];
  for (final bloco in doDia) {
    var cursor = bloco.inicioMinutos;
    while (cursor + duracaoMinutos <= bloco.fimMinutos) {
      final inicio = DateTime(
        diaLocal.year,
        diaLocal.month,
        diaLocal.day,
        cursor ~/ 60,
        cursor % 60,
      );
      final comecaEmMarcacao = ocupados.any(
        (ocupado) => cursor >= ocupado.inicioMinutos && cursor < ocupado.fimMinutos,
      );
      if (!inicio.isBefore(agora) && !comecaEmMarcacao) {
        final hora = horaDeMinutos(cursor);
        if (!livres.contains(hora)) livres.add(hora);
      }
      cursor += passoMinutos;
    }
  }
  return livres;
}

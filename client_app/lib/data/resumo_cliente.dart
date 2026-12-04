import '../models/marcacao.dart';
import '../util/tempo.dart';

class ResumoCliente {
  const ResumoCliente({
    this.profissional,
    this.vezes = 0,
    this.agendadas = 0,
    this.efetuadas = 0,
    this.canceladas = 0,
  });

  final String? profissional;
  final int vezes;
  final int agendadas;
  final int efetuadas;
  final int canceladas;
}

ResumoCliente resumirMarcacoes(List<Marcacao> marcacoes, DateTime agora) {
  var agendadas = 0;
  var efetuadas = 0;
  var canceladas = 0;
  final vezes = <String, int>{};
  final ultima = <String, DateTime>{};

  for (final marcacao in marcacoes) {
    if (marcacao.cancelada) {
      canceladas++;
      continue;
    }
    final quando = combinarDataHora(marcacao.data, marcacao.horaInicio);
    if (quando.isBefore(agora)) {
      efetuadas++;
    } else {
      agendadas++;
    }
    final nome = marcacao.staffNome.trim();
    if (nome.isEmpty) continue;
    vezes[nome] = (vezes[nome] ?? 0) + 1;
    final anterior = ultima[nome];
    if (anterior == null || quando.isAfter(anterior)) ultima[nome] = quando;
  }

  String? escolhido;
  var maximo = 0;
  DateTime? recente;
  for (final entrada in vezes.entries) {
    final quando = ultima[entrada.key];
    final ganha = entrada.value > maximo ||
        (entrada.value == maximo &&
            quando != null &&
            (recente == null || quando.isAfter(recente)));
    if (!ganha) continue;
    escolhido = entrada.key;
    maximo = entrada.value;
    recente = quando;
  }

  return ResumoCliente(
    profissional: escolhido,
    vezes: maximo,
    agendadas: agendadas,
    efetuadas: efetuadas,
    canceladas: canceladas,
  );
}

String textoProfissionais(List<String> nomes) {
  final limpos = nomes.map((nome) => nome.trim()).where((nome) => nome.isNotEmpty).toList();
  if (limpos.isEmpty) return '';
  if (limpos.length == 1) return limpos.first;
  if (limpos.length == 2) return '${limpos[0]} e ${limpos[1]}';
  return '${limpos.sublist(0, limpos.length - 1).join(', ')} e ${limpos.last}';
}

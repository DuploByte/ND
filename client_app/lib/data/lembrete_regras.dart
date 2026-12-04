class RegistoLembrete {
  const RegistoLembrete({
    required this.enviadoEm,
    required this.ultimaTentativa,
    required this.tentativas,
  });

  final DateTime? enviadoEm;
  final DateTime? ultimaTentativa;
  final int tentativas;

  bool get enviado => enviadoEm != null;
}

bool deveEnviarLembrete({
  required DateTime inicio,
  required DateTime agora,
  required Duration antecedencia,
  required bool cancelada,
  required RegistoLembrete? registo,
}) {
  if (cancelada) return false;
  if (registo != null && registo.enviado) return false;
  if (registo != null && registo.tentativas >= 3) return false;
  if (!inicio.isAfter(agora)) return false;
  if (agora.isBefore(inicio.subtract(antecedencia))) return false;
  final tentativa = registo?.ultimaTentativa;
  if (tentativa != null && agora.difference(tentativa) < const Duration(hours: 1)) {
    return false;
  }
  return true;
}

String gerarIcs({
  required int id,
  required String titulo,
  required String descricao,
  required DateTime inicio,
  required DateTime fim,
}) {
  final carimbo = _formatar(DateTime.now().toUtc());
  return [
    'BEGIN:VCALENDAR',
    'VERSION:2.0',
    'PRODID:-//Nature Derme//Agenda//PT',
    'BEGIN:VEVENT',
    'UID:nd-$id@nature-derme',
    'DTSTAMP:${carimbo}Z',
    'DTSTART:${_formatar(inicio)}',
    'DTEND:${_formatar(fim)}',
    'SUMMARY:${_escapar(titulo)}',
    'DESCRIPTION:${_escapar(descricao)}',
    'BEGIN:VALARM',
    'TRIGGER:-PT24H',
    'ACTION:DISPLAY',
    'DESCRIPTION:Lembrete da marcação',
    'END:VALARM',
    'END:VEVENT',
    'END:VCALENDAR',
    '',
  ].join('\r\n');
}

String _formatar(DateTime data) {
  String dois(int valor) => valor.toString().padLeft(2, '0');
  return '${data.year}${dois(data.month)}${dois(data.day)}'
      'T${dois(data.hour)}${dois(data.minute)}${dois(data.second)}';
}

String _escapar(String valor) {
  return valor
      .replaceAll('\\', '\\\\')
      .replaceAll('\n', '\\n')
      .replaceAll(',', '\\,')
      .replaceAll(';', '\\;');
}

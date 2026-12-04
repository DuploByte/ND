import '../data/agenda_exception.dart';

const diasSemana = [
  'Segunda',
  'Terça',
  'Quarta',
  'Quinta',
  'Sexta',
  'Sábado',
  'Domingo',
];

int minutosDeHora(String hora) {
  final partes = hora.split(':');
  if (partes.length < 2) {
    throw AgendaException('Hora inválida. Usa o formato HH:MM.');
  }
  final horas = int.tryParse(partes[0]);
  final minutos = int.tryParse(partes[1]);
  if (horas == null || minutos == null || horas < 0 || minutos < 0 || minutos > 59) {
    throw AgendaException('Hora inválida. Usa o formato HH:MM.');
  }
  if (horas == 24 && minutos == 0) return 24 * 60;
  if (horas > 23) {
    throw AgendaException('Hora inválida. Usa o formato HH:MM.');
  }
  return horas * 60 + minutos;
}

String horaDeMinutos(int minutos) {
  final horas = minutos ~/ 60;
  final mins = minutos % 60;
  return '${horas.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')}:00';
}

String dataIso(DateTime dia) {
  final ano = dia.year.toString().padLeft(4, '0');
  final mes = dia.month.toString().padLeft(2, '0');
  final diaMes = dia.day.toString().padLeft(2, '0');
  return '$ano-$mes-$diaMes';
}

DateTime parseDataIso(String iso) {
  final partes = iso.split('-');
  if (partes.length != 3) {
    throw AgendaException('Data inválida. Usa o formato AAAA-MM-DD.');
  }
  final ano = int.tryParse(partes[0]);
  final mes = int.tryParse(partes[1]);
  final dia = int.tryParse(partes[2]);
  if (ano == null || mes == null || dia == null) {
    throw AgendaException('Data inválida. Usa o formato AAAA-MM-DD.');
  }
  final data = DateTime(ano, mes, dia);
  if (data.year != ano || data.month != mes || data.day != dia) {
    throw AgendaException('Data inválida.');
  }
  return data;
}

DateTime combinarDataHora(DateTime dia, String hora) {
  final minutos = minutosDeHora(hora);
  return DateTime(dia.year, dia.month, dia.day, minutos ~/ 60, minutos % 60);
}

DateTime soData(DateTime dia) => DateTime(dia.year, dia.month, dia.day);

String capitalizar(String texto) {
  if (texto.isEmpty) return texto;
  return '${texto[0].toUpperCase()}${texto.substring(1)}';
}

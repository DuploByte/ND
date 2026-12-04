import 'package:intl/intl.dart';

import '../models/marcacao.dart';
import 'tempo.dart';

String textoMarcacao(Marcacao marcacao) {
  final inicio = combinarDataHora(marcacao.data, marcacao.horaInicio);
  final data = DateFormat('dd/MM/yyyy').format(inicio);
  final hora = DateFormat('HH:mm').format(inicio);
  return 'Olá ${marcacao.clienteNome}, a tua marcação na Nature Derme está confirmada.\n'
      'Serviço: ${marcacao.servicoNome}\n'
      'Com: ${marcacao.staffNome}\n'
      'Data: $data\n'
      'Hora: $hora';
}

String textoLembrete(Marcacao marcacao) {
  final inicio = combinarDataHora(marcacao.data, marcacao.horaInicio);
  final data = DateFormat("EEEE, d 'de' MMMM", 'pt_PT').format(inicio);
  final hora = DateFormat('HH:mm').format(inicio);
  final dia =
      data.isEmpty ? data : '${data[0].toUpperCase()}${data.substring(1)}';
  return 'Olá ${marcacao.clienteNome}, lembrete da Nature Derme.\n'
      'Tens marcação de ${marcacao.servicoNome} com ${marcacao.staffNome}.\n'
      '$dia às $hora.\n'
      'Se precisares de alterar, contacta a funcionária em questão.';
}

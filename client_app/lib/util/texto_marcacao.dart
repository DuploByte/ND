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

import '../data/agenda_remota.dart';
import 'agenda_estado.dart';

Future<void> arranqueAgenda(AgendaEstado estado) async {
  final origem = Uri.base.origin;
  estado.definirRepositorio(AgendaRemota(origem));
}

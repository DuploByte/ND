import 'dart:io';

import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../data/agenda_exception.dart';
import '../models/marcacao.dart';
import '../util/ics.dart';
import '../util/tempo.dart';
import '../util/texto_marcacao.dart';

class CalendarioService {
  static Future<void> adicionar(Marcacao marcacao) async {
    final inicio = combinarDataHora(marcacao.data, marcacao.horaInicio);
    final fim = combinarDataHora(marcacao.data, marcacao.horaFim);
    final titulo = 'Nature Derme — ${marcacao.servicoNome}';
    final descricao = textoMarcacao(marcacao);

    if (Platform.isAndroid || Platform.isIOS) {
      await Add2Calendar.addEvent2Cal(
        Event(
          title: titulo,
          description: descricao,
          startDate: inicio,
          endDate: fim,
          iosParams: const IOSParams(reminder: Duration(hours: 24)),
        ),
      );
      return;
    }

    final pasta = await getTemporaryDirectory();
    final ficheiro = File(p.join(pasta.path, 'nature_derme_${marcacao.id}.ics'));
    await ficheiro.writeAsString(
      gerarIcs(
        id: marcacao.id,
        titulo: titulo,
        descricao: descricao,
        inicio: inicio,
        fim: fim,
      ),
      flush: true,
    );
    await _abrir(ficheiro.path);
  }

  static Future<void> _abrir(String caminho) async {
    if (Platform.isWindows) {
      await Process.run('explorer', [caminho]);
      return;
    }
    if (Platform.isMacOS) {
      final resultado = await Process.run('open', [caminho]);
      if (resultado.exitCode != 0) {
        throw AgendaException('Não foi possível abrir o calendário.');
      }
      return;
    }
    if (Platform.isLinux) {
      final resultado = await Process.run('xdg-open', [caminho]);
      if (resultado.exitCode != 0) {
        throw AgendaException('Não foi possível abrir o calendário.');
      }
      return;
    }
    throw AgendaException('Não foi possível abrir o calendário neste dispositivo.');
  }
}

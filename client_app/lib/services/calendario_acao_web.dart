import 'dart:convert';

import 'package:web/web.dart';

import '../models/marcacao.dart';
import '../util/ics.dart';
import '../util/tempo.dart';
import '../util/texto_marcacao.dart';

Future<void> adicionarAoCalendario(Marcacao marcacao) async {
  final inicio = combinarDataHora(marcacao.data, marcacao.horaInicio);
  final fim = combinarDataHora(marcacao.data, marcacao.horaFim);
  final titulo = 'Nature Derme — ${marcacao.servicoNome}';
  final descricao = textoMarcacao(marcacao);
  final conteudo = gerarIcs(
    id: marcacao.id,
    titulo: titulo,
    descricao: descricao,
    inicio: inicio,
    fim: fim,
  );
  final dados = base64Encode(utf8.encode(conteudo));
  final ancora = HTMLAnchorElement()
    ..href = 'data:text/calendar;charset=utf-8;base64,$dados'
    ..download = 'nature_derme_${marcacao.id}.ics';
  document.body?.append(ancora);
  ancora.click();
  ancora.remove();
}

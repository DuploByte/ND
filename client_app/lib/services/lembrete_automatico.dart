import 'dart:async';

import 'package:intl/intl.dart';

import '../data/agenda_local.dart';
import '../data/lembrete_regras.dart';
import '../util/tempo.dart';
import '../util/texto_marcacao.dart';
import 'correio_clinica.dart';

class LembreteAutomatico {
  Timer? _timer;
  final _emCurso = <int>{};
  bool _avisouSemConta = false;

  /// Opcional: a UI do Flutter pode mostrar estes avisos.
  void Function(String titulo, String corpo)? aoAvisar;

  void ligar(AgendaLocal agenda) {
    _timer?.cancel();
    _verificar(agenda);
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => _verificar(agenda));
  }

  void parar() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _verificar(AgendaLocal agenda) async {
    final conta = await ContaCorreio.ler();
    if (!conta.ativa) return;

    final marcacoes = await agenda.listarMarcacoes();
    final registos = await agenda.lerLembretes();
    final agora = DateTime.now();
    final antecedencia = Duration(hours: conta.horas);
    final devidos = [
      for (final marcacao in marcacoes)
        if (deveEnviarLembrete(
          inicio: combinarDataHora(marcacao.data, marcacao.horaInicio),
          agora: agora,
          antecedencia: antecedencia,
          cancelada: marcacao.cancelada,
          registo: registos[marcacao.id],
        ))
          marcacao,
    ];
    if (devidos.isEmpty) return;

    if (!conta.pronta) {
      if (_avisouSemConta) return;
      _avisouSemConta = true;
      const texto = 'Há lembretes à espera. Falta o email da clínica nas definições.';
      aoAvisar?.call('Nature Derme', texto);
      return;
    }

    for (final marcacao in devidos) {
      if (!_emCurso.add(marcacao.id)) continue;
      final email = marcacao.emailLembrete ?? marcacao.clienteEmail;
      if (email == null) {
        await agenda.registarFalhaLembrete(marcacao.id, 'Sem email.');
        _emCurso.remove(marcacao.id);
        continue;
      }
      final inicio = combinarDataHora(marcacao.data, marcacao.horaInicio);
      final quando = DateFormat("EEEE, d 'de' MMMM 'às' HH:mm", 'pt_PT').format(inicio);
      try {
        await enviarEmailClinica(
          conta: conta,
          destino: email,
          assunto: 'Lembrete da tua marcação na Nature Derme',
          texto: textoLembrete(marcacao),
        );
        await agenda.marcarLembreteEnviado(marcacao.id);
        final texto = 'Lembrete enviado a ${marcacao.clienteNome} para $quando.';
        aoAvisar?.call('Lembrete enviado', texto);
      } catch (erro) {
        final texto = erroDeEnvio(erro);
        await agenda.registarFalhaLembrete(marcacao.id, texto);
        aoAvisar?.call('Lembrete não enviado', '${marcacao.clienteNome}: $texto');
      } finally {
        _emCurso.remove(marcacao.id);
      }
    }
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../estado/agenda_estado.dart';
import '../estado/cliente_estado.dart';
import '../models/servico.dart';
import '../models/staff.dart';
import '../util/tempo.dart';
import '../widgets/barra.dart';
import '../widgets/largura.dart';
import 'sucesso_screen.dart';

class ConfirmacaoScreen extends StatefulWidget {
  const ConfirmacaoScreen({
    super.key,
    required this.servico,
    required this.staff,
    required this.dia,
    required this.horaInicio,
  });

  final Servico servico;
  final Staff staff;
  final DateTime dia;
  final String horaInicio;

  @override
  State<ConfirmacaoScreen> createState() => _ConfirmacaoScreenState();
}

class _ConfirmacaoScreenState extends State<ConfirmacaoScreen> {
  final _notas = TextEditingController();
  bool _aEnviar = false;
  String? _emailLembrete;

  @override
  void initState() {
    super.initState();
    _emailLembrete = ClienteEstado.instancia.conta?.email;
  }

  @override
  void dispose() {
    _notas.dispose();
    super.dispose();
  }

  Future<void> _alterarEmail() async {
    final controlador = TextEditingController(text: _emailLembrete ?? '');
    final resultado = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Email do lembrete'),
          content: TextField(
            controller: controlador,
            autofocus: true,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            decoration: const InputDecoration(labelText: 'Email'),
            onSubmitted: (valor) => Navigator.pop(context, valor.trim()),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            FilledButton(
              onPressed: () => Navigator.pop(context, controlador.text.trim()),
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
    controlador.dispose();
    if (!mounted || resultado == null || resultado.isEmpty) return;
    setState(() => _emailLembrete = resultado);
  }

  Future<void> _confirmar() async {
    final conta = ClienteEstado.instancia.conta;
    if (conta == null) return;

    setState(() => _aEnviar = true);
    try {
      final notas = _notas.text.trim();
      final marcacao = await AgendaEstado.instancia.repositorio.criarMarcacao(
        clienteNome: conta.nome,
        clienteEmail: conta.email,
        emailLembrete: _emailLembrete,
        clienteTelefone: conta.telefone,
        staffId: widget.staff.id,
        servicoId: widget.servico.id,
        data: widget.dia,
        horaInicio: widget.horaInicio,
        notas: notas.isEmpty ? null : notas,
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => SucessoScreen(marcacao: marcacao)),
      );
    } catch (erro) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro.toString())));
    } finally {
      if (mounted) setState(() => _aEnviar = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final conta = ClienteEstado.instancia.conta;
    final dataFormatada = capitalizar(DateFormat("EEEE, d 'de' MMMM", 'pt_PT').format(widget.dia));
    final horaExibida = widget.horaInicio.substring(0, 5);
    final tema = Theme.of(context);

    return Scaffold(
      appBar: Barra(title: const Text('Confirmar marcação')),
      body: Largura(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.servico.nome,
                      style: tema.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text('Com ${widget.staff.nome}'),
                    const SizedBox(height: 4),
                    Text('$dataFormatada às $horaExibida'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (conta == null)
              const Text('Entra na conta para marcar.')
            else
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(conta.nome, style: tema.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(conta.telefone),
                      const SizedBox(height: 4),
                      Text(_emailLembrete ?? conta.email),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: _aEnviar ? null : _alterarEmail,
                          child: const Text('Alterar email'),
                        ),
                      ),
                      Text(
                        'O lembrete vai para este email. A conta não muda.',
                        style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            TextField(
              controller: _notas,
              decoration: const InputDecoration(labelText: 'Notas, se quiseres'),
              maxLines: 2,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _aEnviar || conta == null ? null : _confirmar,
              child: _aEnviar
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text('Marcar · $dataFormatada · $horaExibida'),
            ),
          ],
        ),
      ),
    );
  }
}

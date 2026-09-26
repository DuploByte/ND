import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../estado/agenda_estado.dart';
import '../models/servico.dart';
import '../models/staff.dart';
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
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _telefoneController = TextEditingController();
  final _notasController = TextEditingController();
  bool _aEnviar = false;

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _telefoneController.dispose();
    _notasController.dispose();
    super.dispose();
  }

  Future<void> _confirmar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _aEnviar = true);
    try {
      final marcacao = await AgendaEstado.instancia.repositorio.criarMarcacao(
        clienteNome: _nomeController.text.trim(),
        clienteEmail: _emailController.text.trim(),
        clienteTelefone: _telefoneController.text.trim(),
        staffId: widget.staff.id,
        servicoId: widget.servico.id,
        data: widget.dia,
        horaInicio: widget.horaInicio,
        notas: _vazio(_notasController.text),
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

  String? _vazio(String valor) {
    final limpo = valor.trim();
    return limpo.isEmpty ? null : limpo;
  }

  @override
  Widget build(BuildContext context) {
    final dataFormatada = DateFormat('EEEE, d MMMM', 'pt_PT').format(widget.dia);
    final horaExibida = widget.horaInicio.substring(0, 5);

    return Scaffold(
      appBar: AppBar(title: const Text('Confirmar marcação')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.servico.nome,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text('Com ${widget.staff.nome}'),
                          const SizedBox(height: 4),
                          Text('$dataFormatada às $horaExibida'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('Dados do cliente', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nomeController,
                          decoration: const InputDecoration(labelText: 'Nome'),
                          textCapitalization: TextCapitalization.words,
                          validator: (valor) =>
                              (valor == null || valor.trim().isEmpty) ? 'Preenche o nome.' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _telefoneController,
                          decoration: const InputDecoration(labelText: 'Telefone'),
                          keyboardType: TextInputType.phone,
                          validator: (valor) {
                            final digitos = (valor ?? '').replaceAll(RegExp(r'\D'), '');
                            if (digitos.length < 9) return 'Indica um número de telefone válido.';
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _emailController,
                          decoration: const InputDecoration(labelText: 'Email'),
                          keyboardType: TextInputType.emailAddress,
                          validator: (valor) {
                            final texto = valor?.trim() ?? '';
                            final partes = texto.split('@');
                            if (partes.length != 2 || partes[0].isEmpty || !partes[1].contains('.')) {
                              return 'Indica um email válido.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _notasController,
                          decoration: const InputDecoration(labelText: 'Notas'),
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _aEnviar ? null : _confirmar,
                    style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                    child: _aEnviar
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Confirmar marcação'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

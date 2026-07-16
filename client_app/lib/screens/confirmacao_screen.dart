import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/servico.dart';
import '../models/staff.dart';
import '../services/api_service.dart';
import 'sucesso_screen.dart';

class ConfirmacaoScreen extends StatefulWidget {
  final Servico servico;
  final Staff staff;
  final DateTime dia;
  final String horaInicio; // "HH:MM:SS"

  const ConfirmacaoScreen({
    super.key,
    required this.servico,
    required this.staff,
    required this.dia,
    required this.horaInicio,
  });

  @override
  State<ConfirmacaoScreen> createState() => _ConfirmacaoScreenState();
}

class _ConfirmacaoScreenState extends State<ConfirmacaoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _telefoneController = TextEditingController();
  final _notasController = TextEditingController();

  final ApiService _api = ApiService();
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
      await _api.criarMarcacao(
        clienteNome: _nomeController.text.trim(),
        clienteEmail: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
        clienteTelefone:
            _telefoneController.text.trim().isEmpty ? null : _telefoneController.text.trim(),
        staffId: widget.staff.id,
        servicoId: widget.servico.id,
        data: widget.dia,
        horaInicio: widget.horaInicio,
        notas: _notasController.text.trim().isEmpty ? null : _notasController.text.trim(),
      );

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => SucessoScreen(
            servico: widget.servico,
            staff: widget.staff,
            dia: widget.dia,
            horaInicio: widget.horaInicio,
          ),
        ),
      );
    } catch (erro) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(erro.toString())),
      );
    } finally {
      if (mounted) setState(() => _aEnviar = false);
    }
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
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.servico.nome,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('Com ${widget.staff.nome}'),
                  const SizedBox(height: 4),
                  Text('$dataFormatada às $horaExibida'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('Os teus dados', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _nomeController,
                  decoration: const InputDecoration(labelText: 'Nome *', border: OutlineInputBorder()),
                  validator: (valor) =>
                      (valor == null || valor.trim().isEmpty) ? 'Preenche o teu nome.' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    helperText: 'Para receberes a confirmação e o lembrete',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _telefoneController,
                  decoration: const InputDecoration(labelText: 'Telefone', border: OutlineInputBorder()),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notasController,
                  decoration: const InputDecoration(
                    labelText: 'Notas (opcional)',
                    border: OutlineInputBorder(),
                  ),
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
                    width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Confirmar marcação'),
          ),
        ],
      ),
    );
  }
}

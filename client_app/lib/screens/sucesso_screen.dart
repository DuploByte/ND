import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/servico.dart';
import '../models/staff.dart';
import 'servico_screen.dart';

class SucessoScreen extends StatelessWidget {
  final Servico servico;
  final Staff staff;
  final DateTime dia;
  final String horaInicio;

  const SucessoScreen({
    super.key,
    required this.servico,
    required this.staff,
    required this.dia,
    required this.horaInicio,
  });

  @override
  Widget build(BuildContext context) {
    final dataFormatada = DateFormat('EEEE, d MMMM', 'pt_PT').format(dia);
    final horaExibida = horaInicio.substring(0, 5);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 72),
              const SizedBox(height: 16),
              Text('Marcação confirmada!',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(
                '${servico.nome} com ${staff.nome}\n$dataFormatada às $horaExibida',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const ServicoScreen()),
                    (route) => false,
                  );
                },
                child: const Text('Concluir'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/servico.dart';
import '../models/staff.dart';
import '../services/api_service.dart';
import 'confirmacao_screen.dart';

class SlotsScreen extends StatefulWidget {
  final Servico servico;
  final Staff staff;
  const SlotsScreen({super.key, required this.servico, required this.staff});

  @override
  State<SlotsScreen> createState() => _SlotsScreenState();
}

class _SlotsScreenState extends State<SlotsScreen> {
  final ApiService _api = ApiService();
  late DateTime _diaSelecionado;
  Future<List<String>>? _slotsFuture;

  // Próximos 21 dias para escolher (dá para cobrir umas 3 semanas de agenda)
  late final List<DateTime> _proximosDias;

  @override
  void initState() {
    super.initState();
    final hoje = DateTime.now();
    _proximosDias = List.generate(
      21,
      (i) => DateTime(hoje.year, hoje.month, hoje.day + i),
    );
    _diaSelecionado = _proximosDias.first;
    _carregarSlots();
  }

  void _carregarSlots() {
    setState(() {
      _slotsFuture = _api.obterSlots(
        staffId: widget.staff.id,
        servicoId: widget.servico.id,
        dia: _diaSelecionado,
      );
    });
  }

  void _selecionarDia(DateTime dia) {
    setState(() => _diaSelecionado = dia);
    _carregarSlots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Com ${widget.staff.nome}')),
      body: Column(
        children: [
          SizedBox(
            height: 80,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: _proximosDias.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final dia = _proximosDias[index];
                final selecionado = _mesmoDia(dia, _diaSelecionado);
                return _CartaoDia(
                  dia: dia,
                  selecionado: selecionado,
                  onTap: () => _selecionarDia(dia),
                );
              },
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: FutureBuilder<List<String>>(
              future: _slotsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return RefreshIndicator(
                    onRefresh: () async {
                      _carregarSlots();
                      await _slotsFuture;
                    },
                    child: ListView(
                      children: [
                        const SizedBox(height: 120),
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(snapshot.error.toString(), textAlign: TextAlign.center),
                        ),
                      ],
                    ),
                  );
                }

                final slots = snapshot.data ?? [];
                if (slots.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () async {
                      _carregarSlots();
                      await _slotsFuture;
                    },
                    child: ListView(
                      children: const [
                        SizedBox(height: 120),
                        Center(child: Text('Sem horários livres neste dia.')),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    _carregarSlots();
                    await _slotsFuture;
                  },
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 2.4,
                    ),
                    itemCount: slots.length,
                    itemBuilder: (context, index) {
                      final horaCompleta = slots[index]; // "HH:MM:SS"
                      final horaExibida = horaCompleta.substring(0, 5);
                      return OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ConfirmacaoScreen(
                                servico: widget.servico,
                                staff: widget.staff,
                                dia: _diaSelecionado,
                                horaInicio: horaCompleta,
                              ),
                            ),
                          );
                        },
                        child: Text(horaExibida),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  bool _mesmoDia(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _CartaoDia extends StatelessWidget {
  final DateTime dia;
  final bool selecionado;
  final VoidCallback onTap;

  const _CartaoDia({required this.dia, required this.selecionado, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final diaSemana = DateFormat('EEE', 'pt_PT').format(dia);
    final cor = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 56,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selecionado ? cor.primary : cor.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              diaSemana.toUpperCase(),
              style: TextStyle(
                fontSize: 11,
                color: selecionado ? cor.onPrimary : cor.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${dia.day}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: selecionado ? cor.onPrimary : cor.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

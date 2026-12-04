import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../estado/agenda_estado.dart';
import '../models/servico.dart';
import '../models/staff.dart';
import '../util/tempo.dart';
import '../widgets/barra.dart';
import '../widgets/largura.dart';
import '../widgets/seletor_dia_hora.dart';
import 'confirmacao_screen.dart';

class SlotsScreen extends StatefulWidget {
  const SlotsScreen({super.key, required this.servico, required this.staff});

  final Servico servico;
  final Staff staff;

  @override
  State<SlotsScreen> createState() => _SlotsScreenState();
}

class _SlotsScreenState extends State<SlotsScreen> {
  late DateTime _dia;
  String? _hora;
  Future<List<String>>? _slotsFuture;
  late final List<DateTime> _dias;

  @override
  void initState() {
    super.initState();
    final hoje = soData(DateTime.now());
    _dias = List.generate(45, (i) => hoje.add(Duration(days: i)));
    _dia = _dias.first;
    _carregarSlots();
  }

  void _carregarSlots() {
    setState(() {
      _hora = null;
      _slotsFuture = AgendaEstado.instancia.repositorio.obterSlots(
        staffId: widget.staff.id,
        servicoId: widget.servico.id,
        dia: _dia,
      );
    });
  }

  void _escolherDia(DateTime dia) {
    setState(() => _dia = soData(dia));
    _carregarSlots();
  }

  String _rotuloBotao() {
    if (_hora == null) return 'Escolhe o dia e a hora';
    final data = capitalizar(DateFormat("EEEE, d 'de' MMMM", 'pt_PT').format(_dia));
    return 'Continuar · $data · ${_hora!.substring(0, 5)}';
  }

  void _continuar() {
    final hora = _hora;
    if (hora == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ConfirmacaoScreen(
          servico: widget.servico,
          staff: widget.staff,
          dia: _dia,
          horaInicio: hora,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: Barra(title: Text(widget.servico.nome)),
      body: Largura(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.staff.nome,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                '${widget.servico.duracaoMinutos} min',
                style: TextStyle(color: cor.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: FutureBuilder<List<String>>(
                  future: _slotsFuture,
                  builder: (context, snapshot) {
                    final erro = snapshot.hasError ? snapshot.error.toString() : null;
                    return SeletorDiaHora(
                      dias: _dias,
                      dia: _dia,
                      hora: _hora,
                      horas: snapshot.data,
                      aCarregar: snapshot.connectionState == ConnectionState.waiting,
                      mensagemVazia: erro ?? 'Não há horas livres neste dia.',
                      aoEscolherDia: _escolherDia,
                      aoEscolherHora: (hora) => setState(() => _hora = hora),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Material(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Align(
              alignment: Alignment.center,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _hora == null ? null : _continuar,
                    child: Text(_rotuloBotao()),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

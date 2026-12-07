import 'package:flutter/material.dart';

import '../../data/agenda_repository.dart';
import '../../estado/agenda_estado.dart';
import '../../models/horario.dart';
import '../../models/staff.dart';
import '../../util/tempo.dart';
import '../../widgets/barra.dart';
import '../../widgets/largura.dart';

class HorariosGestaoScreen extends StatefulWidget {
  const HorariosGestaoScreen({super.key});

  @override
  State<HorariosGestaoScreen> createState() => _HorariosGestaoScreenState();
}

class _HorariosGestaoScreenState extends State<HorariosGestaoScreen> {
  List<Staff> _staff = [];
  int? _staffId;
  int _diaSemana = 0;
  TimeOfDay? _inicio;
  TimeOfDay? _fim;
  Future<List<Horario>>? _horarios;
  bool _aCarregarStaff = true;
  String? _erroStaff;

  AgendaRepository get _agenda => AgendaEstado.instancia.repositorio;

  @override
  void initState() {
    super.initState();
    _carregarStaff();
  }

  Future<void> _carregarStaff() async {
    try {
      final lista = await _agenda.listarStaff();
      if (!mounted) return;
      setState(() {
        _staff = lista;
        _aCarregarStaff = false;
        _staffId = lista.isEmpty ? null : lista.first.id;
      });
      _carregarHorarios();
    } catch (erro) {
      if (!mounted) return;
      setState(() {
        _aCarregarStaff = false;
        _erroStaff = erro.toString();
      });
    }
  }

  void _carregarHorarios() {
    final id = _staffId;
    if (id == null) {
      setState(() {
        _horarios = Future.value([]);
      });
      return;
    }
    setState(() {
      _horarios = _agenda.listarHorarios(id);
    });
  }

  Future<TimeOfDay?> _escolherHora(TimeOfDay inicial) {
    return showTimePicker(
      context: context,
      initialTime: inicial,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }

  Future<void> _adicionar() async {
    final staffId = _staffId;
    if (staffId == null) {
      _aviso('Adiciona um profissional primeiro.');
      return;
    }
    if (_inicio == null || _fim == null) {
      _aviso('Escolhe a hora de início e de fim.');
      return;
    }
    try {
      await _agenda.criarHorario(
        staffId: staffId,
        diaSemana: _diaSemana,
        horaInicio: _textoHora(_inicio!),
        horaFim: _textoHora(_fim!),
      );
      setState(() {
        _inicio = null;
        _fim = null;
      });
      _carregarHorarios();
    } catch (erro) {
      _aviso(erro);
    }
  }

  String _textoHora(TimeOfDay hora) {
    final horas = hora.hour.toString().padLeft(2, '0');
    final minutos = hora.minute.toString().padLeft(2, '0');
    return '$horas:$minutos';
  }

  Future<void> _remover(int id) async {
    try {
      await _agenda.apagarHorario(id);
      _carregarHorarios();
    } catch (erro) {
      _aviso(erro);
    }
  }

  void _aviso(Object erro) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro.toString())));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: Barra(title: const Text('Horários')),
      body: Largura(
        child: _aCarregarStaff
            ? const Center(child: CircularProgressIndicator())
            : _erroStaff != null
                ? Center(child: Text(_erroStaff!))
                : Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            if (_staff.isEmpty)
                              const Text('Adiciona um profissional antes de definir horários.')
                            else
                              DropdownButtonFormField<int>(
                                isExpanded: true,
                                initialValue: _staffId,
                                decoration: const InputDecoration(labelText: 'Profissional'),
                                items: [
                                  for (final pessoa in _staff)
                                    DropdownMenuItem(
                                      value: pessoa.id,
                                      child: Text(pessoa.ativo ? pessoa.nome : '${pessoa.nome} (inativo)'),
                                    ),
                                ],
                                onChanged: (valor) {
                                  setState(() => _staffId = valor);
                                  _carregarHorarios();
                                },
                              ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<int>(
                              isExpanded: true,
                              initialValue: _diaSemana,
                              decoration: const InputDecoration(labelText: 'Dia'),
                              items: [
                                for (var i = 0; i < diasSemana.length; i++)
                                  DropdownMenuItem(value: i, child: Text(diasSemana[i])),
                              ],
                              onChanged: (valor) {
                                if (valor != null) setState(() => _diaSemana = valor);
                              },
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () async {
                                      final hora = await _escolherHora(
                                        _inicio ?? const TimeOfDay(hour: 9, minute: 0),
                                      );
                                      if (hora != null) setState(() => _inicio = hora);
                                    },
                                    child: Text(_inicio == null ? 'Início' : _inicio!.format(context)),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () async {
                                      final hora = await _escolherHora(
                                        _fim ?? const TimeOfDay(hour: 18, minute: 0),
                                      );
                                      if (hora != null) setState(() => _fim = hora);
                                    },
                                    child: Text(_fim == null ? 'Fim' : _fim!.format(context)),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerRight,
                              child: FilledButton(
                                onPressed: _staff.isEmpty ? null : _adicionar,
                                child: const Text('Adicionar horário'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Expanded(
                        child: FutureBuilder<List<Horario>>(
                          future: _horarios,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return const Center(child: CircularProgressIndicator());
                            }
                            if (snapshot.hasError) {
                              return Center(child: Text(snapshot.error.toString()));
                            }
                            final lista = snapshot.data ?? [];
                            if (lista.isEmpty) {
                              return const Center(child: Text('Sem horários para este profissional.'));
                            }
                            return ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: lista.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final horario = lista[index];
                                final inicio = horario.horaInicio.substring(0, 5);
                                final fim = horario.horaFim.substring(0, 5);
                                return Card(
                                  child: ListTile(
                                    title: Text('${diasSemana[horario.diaSemana]} · $inicio – $fim'),
                                    trailing: IconButton(
                                      tooltip: 'Remover',
                                      onPressed: () => _remover(horario.id),
                                      icon: const Icon(Icons.delete_outline),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}

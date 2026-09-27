import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/agenda_repository.dart';
import '../../estado/agenda_estado.dart';
import '../../models/servico.dart';
import '../../models/staff.dart';
import '../../util/tempo.dart';
import '../../widgets/largura.dart';
import '../../widgets/seletor_dia_hora.dart';

class NovaMarcacaoScreen extends StatefulWidget {
  const NovaMarcacaoScreen({super.key});

  @override
  State<NovaMarcacaoScreen> createState() => _NovaMarcacaoScreenState();
}

class _NovaMarcacaoScreenState extends State<NovaMarcacaoScreen> {
  final _nome = TextEditingController();
  final _telefone = TextEditingController();
  final _email = TextEditingController();

  List<Servico> _servicos = [];
  List<Staff> _staff = [];
  int? _servicoId;
  int? _staffId;
  DateTime _dia = soData(DateTime.now());
  String? _hora;
  Future<List<String>>? _slots;
  bool _aCarregar = true;
  bool _aGuardar = false;
  String? _erro;
  late final List<DateTime> _dias = List.generate(
    45,
    (i) => soData(DateTime.now()).add(Duration(days: i)),
  );

  AgendaRepository get _agenda => AgendaEstado.instancia.repositorio;

  @override
  void initState() {
    super.initState();
    _carregarServicos();
  }

  @override
  void dispose() {
    _nome.dispose();
    _telefone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _carregarServicos() async {
    try {
      final lista = await _agenda.listarServicosAtivos();
      if (!mounted) return;
      setState(() {
        _servicos = lista;
        _aCarregar = false;
        _servicoId = lista.isEmpty ? null : lista.first.id;
      });
      await _carregarStaff();
    } catch (erro) {
      if (!mounted) return;
      setState(() {
        _aCarregar = false;
        _erro = erro.toString();
      });
    }
  }

  Future<void> _carregarStaff() async {
    final servicoId = _servicoId;
    if (servicoId == null) {
      setState(() {
        _staff = [];
        _staffId = null;
        _hora = null;
        _slots = Future.value([]);
      });
      return;
    }
    final lista = await _agenda.listarStaffDoServico(servicoId);
    if (!mounted) return;
    setState(() {
      _staff = lista;
      _staffId = lista.isEmpty ? null : lista.first.id;
      _hora = null;
    });
    _carregarSlots();
  }

  void _carregarSlots() {
    final staffId = _staffId;
    final servicoId = _servicoId;
    if (staffId == null || servicoId == null) {
      setState(() {
        _slots = Future.value([]);
      });
      return;
    }
    setState(() {
      _hora = null;
      _slots = _agenda.obterSlots(staffId: staffId, servicoId: servicoId, dia: _dia);
    });
  }

  Future<void> _guardar() async {
    final staffId = _staffId;
    final servicoId = _servicoId;
    final hora = _hora;
    if (servicoId == null || staffId == null || hora == null) {
      setState(() => _erro = 'Escolhe o serviço, o profissional e a hora.');
      return;
    }
    setState(() {
      _aGuardar = true;
      _erro = null;
    });
    try {
      await _agenda.criarMarcacao(
        clienteNome: _nome.text,
        clienteTelefone: _telefone.text,
        clienteEmail: _email.text,
        staffId: staffId,
        servicoId: servicoId,
        data: _dia,
        horaInicio: hora,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (erro) {
      if (!mounted) return;
      setState(() => _erro = erro.toString());
    } finally {
      if (mounted) setState(() => _aGuardar = false);
    }
  }

  String _rotuloBotao() {
    if (_hora == null) return 'Escolhe o dia e a hora';
    final data = DateFormat("EEEE, d 'de' MMMM", 'pt_PT').format(_dia);
    return 'Marcar · $data · ${_hora!.substring(0, 5)}';
  }

  @override
  Widget build(BuildContext context) {
    final podeMarcar = !_aGuardar && _servicos.isNotEmpty && _hora != null;
    return Scaffold(
      appBar: AppBar(title: const Text('Nova marcação')),
      body: _aCarregar
          ? const Center(child: CircularProgressIndicator())
          : Largura(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  if (_servicos.isEmpty)
                    const Text('Adiciona um serviço ativo antes de marcar.')
                  else ...[
                    DropdownButtonFormField<int>(
                      initialValue: _servicoId,
                      decoration: const InputDecoration(labelText: 'Serviço'),
                      items: [
                        for (final servico in _servicos)
                          DropdownMenuItem(value: servico.id, child: Text(servico.nome)),
                      ],
                      onChanged: (valor) async {
                        setState(() => _servicoId = valor);
                        try {
                          await _carregarStaff();
                        } catch (erro) {
                          if (mounted) setState(() => _erro = erro.toString());
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    if (_staff.isEmpty)
                      const Text('Este serviço ainda não tem um profissional associado.')
                    else
                      DropdownButtonFormField<int>(
                        key: ValueKey(_servicoId),
                        initialValue: _staffId,
                        decoration: const InputDecoration(labelText: 'Profissional'),
                        items: [
                          for (final pessoa in _staff)
                            DropdownMenuItem(value: pessoa.id, child: Text(pessoa.nome)),
                        ],
                        onChanged: (valor) {
                          setState(() => _staffId = valor);
                          _carregarSlots();
                        },
                      ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _nome,
                      decoration: const InputDecoration(labelText: 'Nome do cliente'),
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _telefone,
                      decoration: const InputDecoration(labelText: 'Telefone'),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _email,
                      decoration: const InputDecoration(labelText: 'Email'),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    FutureBuilder<List<String>>(
                      future: _slots,
                      builder: (context, snapshot) {
                        final aCarregar = snapshot.connectionState == ConnectionState.waiting;
                        return SeletorDiaHora(
                          dias: _dias,
                          dia: _dia,
                          hora: _hora,
                          horas: snapshot.data,
                          aCarregar: aCarregar,
                          aoEscolherDia: (dia) {
                            setState(() => _dia = dia);
                            _carregarSlots();
                          },
                          aoEscolherHora: (hora) => setState(() => _hora = hora),
                        );
                      },
                    ),
                  ],
                  if (_erro != null) ...[
                    const SizedBox(height: 12),
                    Text(_erro!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  ],
                ],
              ),
            ),
      bottomNavigationBar: _aCarregar
          ? null
          : Material(
              color: const Color(0xFFF3F6F4),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: podeMarcar ? _guardar : null,
                          child: _aGuardar
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Text(_rotuloBotao()),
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

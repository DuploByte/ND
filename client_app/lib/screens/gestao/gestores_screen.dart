import 'package:flutter/material.dart';

import '../../data/agenda_remota.dart';
import '../../estado/agenda_estado.dart';
import '../../estado/cliente_estado.dart';
import '../../widgets/barra.dart';
import '../../widgets/largura.dart';

class GestoresScreen extends StatefulWidget {
  const GestoresScreen({super.key});

  @override
  State<GestoresScreen> createState() => _GestoresScreenState();
}

class _GestoresScreenState extends State<GestoresScreen> {
  final _email = TextEditingController();
  List<String> _emails = [];
  bool _aCarregar = true;
  bool _aGuardar = false;

  @override
  void initState() {
    super.initState();
    _ler();
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  AgendaRemota _remoto() {
    final repo = AgendaEstado.instancia.repositorio;
    if (repo is AgendaRemota) return repo;
    throw StateError('Abre a gestão no site, em /admin.');
  }

  Future<void> _ler() async {
    try {
      final emails = await _remoto().listarEmailsGestao();
      if (!mounted) return;
      setState(() {
        _emails = emails;
        _aCarregar = false;
      });
    } catch (erro) {
      if (!mounted) return;
      setState(() => _aCarregar = false);
      _aviso(erro.toString());
    }
  }

  Future<void> _associar() async {
    setState(() => _aGuardar = true);
    try {
      final emails = await _remoto().associarEmailGestao(_email.text);
      if (!mounted) return;
      setState(() => _emails = emails);
      _email.clear();
    } catch (erro) {
      _aviso(erro.toString());
    } finally {
      if (mounted) setState(() => _aGuardar = false);
    }
  }

  Future<void> _retirar(String email) async {
    setState(() => _aGuardar = true);
    try {
      final emails = await _remoto().retirarEmailGestao(email);
      if (!mounted) return;
      setState(() => _emails = emails);
    } catch (erro) {
      _aviso(erro.toString());
    } finally {
      if (mounted) setState(() => _aGuardar = false);
    }
  }

  void _aviso(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    final meuEmail = ClienteEstado.instancia.conta?.email;
    return Scaffold(
      appBar: Barra(title: const Text('Emails da gestão')),
      body: _aCarregar
          ? const Center(child: CircularProgressIndicator())
          : Largura(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    'Quem entrar com um destes emails abre a gestão. Os outros emails abrem a área de cliente.',
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                    onSubmitted: (_) => _aGuardar ? null : _associar(),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _aGuardar ? null : _associar,
                    child: const Text('Associar à gestão'),
                  ),
                  const SizedBox(height: 16),
                  for (final email in _emails)
                    Card(
                      child: ListTile(
                        title: Text(email),
                        subtitle: email == meuEmail ? const Text('Esta conta') : null,
                        trailing: IconButton(
                          tooltip: 'Retirar',
                          onPressed: _aGuardar ? null : () => _retirar(email),
                          icon: const Icon(Icons.close),
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

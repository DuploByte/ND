import 'package:flutter/material.dart';

import '../estado/agenda_estado.dart';
import '../services/definicoes.dart';
import '../widgets/barra.dart';

class DefinicoesScreen extends StatefulWidget {
  const DefinicoesScreen({super.key});

  @override
  State<DefinicoesScreen> createState() => _DefinicoesScreenState();
}

class _DefinicoesScreenState extends State<DefinicoesScreen> {
  final _url = TextEditingController();
  bool _aCarregar = true;
  bool _aGuardar = false;

  @override
  void initState() {
    super.initState();
    _ler();
  }

  Future<void> _ler() async {
    final url = await Definicoes.url();
    if (!mounted) return;
    setState(() {
      _url.text = url ?? '';
      _aCarregar = false;
    });
  }

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    setState(() => _aGuardar = true);
    try {
      await AgendaEstado.instancia.usarRemoto(_url.text);
      if (!mounted) return;
      Navigator.pop(context);
    } catch (erro) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro.toString())));
    } finally {
      if (mounted) setState(() => _aGuardar = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: Barra(title: const Text('Ligar ao computador')),
      body: _aCarregar
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const Text(
                      'Cola o endereço público que aparece na gestão do Windows. Com o computador ligado, a marcação funciona em qualquer sítio.',
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _url,
                      decoration: const InputDecoration(
                        labelText: 'Endereço',
                        hintText: 'https://o-teu-nome.ngrok-free.dev',
                      ),
                      keyboardType: TextInputType.url,
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _aGuardar ? null : _guardar,
                      child: _aGuardar
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Guardar'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

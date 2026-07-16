import 'package:flutter/material.dart';

import '../models/servico.dart';
import '../services/api_service.dart';
import 'staff_screen.dart';

class ServicoScreen extends StatefulWidget {
  const ServicoScreen({super.key});

  @override
  State<ServicoScreen> createState() => _ServicoScreenState();
}

class _ServicoScreenState extends State<ServicoScreen> {
  final ApiService _api = ApiService();
  late Future<List<Servico>> _servicosFuture;

  @override
  void initState() {
    super.initState();
    _servicosFuture = _api.listarServicos();
  }

  void _recarregar() {
    setState(() {
      _servicosFuture = _api.listarServicos();
    });
  }

  Future<void> _recarregarAsync() async {
    setState(() {
      _servicosFuture = _api.listarServicos();
    });
    await _servicosFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nature Derme')),
      body: FutureBuilder<List<Servico>>(
        future: _servicosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _ErroCarregar(
              mensagem: snapshot.error.toString(),
              aoTentarNovamente: _recarregar,
            );
          }

          final servicos = snapshot.data ?? [];
          if (servicos.isEmpty) {
            return RefreshIndicator(
              onRefresh: _recarregarAsync,
              child: ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(child: Text('Ainda não há serviços disponíveis.')),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _recarregarAsync,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: servicos.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final servico = servicos[index];
                return Card(
                  child: ListTile(
                    title: Text(servico.nome, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      servico.preco != null
                          ? '${servico.duracaoMinutos} min · ${servico.preco!.toStringAsFixed(2)} €'
                          : '${servico.duracaoMinutos} min',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => StaffScreen(servico: servico)),
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _ErroCarregar extends StatelessWidget {
  final String mensagem;
  final VoidCallback aoTentarNovamente;

  const _ErroCarregar({required this.mensagem, required this.aoTentarNovamente});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(mensagem, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: aoTentarNovamente, child: const Text('Tentar novamente')),
          ],
        ),
      ),
    );
  }
}

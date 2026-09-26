import 'package:flutter/material.dart';

import '../estado/agenda_estado.dart';
import '../models/servico.dart';
import '../widgets/erro_carregar.dart';
import '../widgets/largura.dart';
import 'staff_screen.dart';

class ServicoScreen extends StatefulWidget {
  const ServicoScreen({super.key});

  @override
  State<ServicoScreen> createState() => _ServicoScreenState();
}

class _ServicoScreenState extends State<ServicoScreen> {
  late Future<List<Servico>> _servicosFuture;

  @override
  void initState() {
    super.initState();
    _servicosFuture = AgendaEstado.instancia.repositorio.listarServicosAtivos();
  }

  void _recarregar() {
    setState(() {
      _servicosFuture = AgendaEstado.instancia.repositorio.listarServicosAtivos();
    });
  }

  Future<void> _recarregarAsync() async {
    _recarregar();
    await _servicosFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Escolhe o serviço')),
      body: Largura(
        child: FutureBuilder<List<Servico>>(
          future: _servicosFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return ErroCarregar(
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
                    Center(child: Text('Ainda não há serviços disponíveis.', textAlign: TextAlign.center)),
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
                  final detalhe = servico.preco != null
                      ? '${servico.duracaoMinutos} min · ${servico.preco!.toStringAsFixed(2)} €'
                      : '${servico.duracaoMinutos} min';
                  return Card(
                    child: ListTile(
                      title: Text(servico.nome, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(detalhe),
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
      ),
    );
  }
}

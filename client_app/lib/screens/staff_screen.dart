import 'package:flutter/material.dart';

import '../estado/agenda_estado.dart';
import '../models/servico.dart';
import '../models/staff.dart';
import '../widgets/barra.dart';
import '../widgets/largura.dart';
import 'slots_screen.dart';

class StaffScreen extends StatefulWidget {
  const StaffScreen({super.key, required this.servico});

  final Servico servico;

  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen> {
  late Future<List<Staff>> _staffFuture;

  @override
  void initState() {
    super.initState();
    _staffFuture = AgendaEstado.instancia.repositorio.listarStaffDoServico(widget.servico.id);
  }

  Future<void> _recarregarAsync() async {
    setState(() {
      _staffFuture = AgendaEstado.instancia.repositorio.listarStaffDoServico(widget.servico.id);
    });
    await _staffFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: Barra(title: Text(widget.servico.nome)),
      body: Largura(
        child: FutureBuilder<List<Staff>>(
          future: _staffFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text(snapshot.error.toString(), textAlign: TextAlign.center));
            }

            final staff = snapshot.data ?? [];
            if (staff.isEmpty) {
              return RefreshIndicator(
                onRefresh: _recarregarAsync,
                child: ListView(
                  children: const [
                    SizedBox(height: 120),
                    Center(child: Text('Sem profissionais disponíveis para este serviço.')),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: _recarregarAsync,
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: staff.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final pessoa = staff[index];
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(child: Text(pessoa.nome[0].toUpperCase())),
                      title: Text(pessoa.nome),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SlotsScreen(servico: widget.servico, staff: pessoa),
                          ),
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

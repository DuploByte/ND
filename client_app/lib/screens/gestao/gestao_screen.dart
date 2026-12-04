import 'package:flutter/material.dart';

import '../../estado/cliente_estado.dart';
import '../../util/navegar.dart' if (dart.library.html) '../../util/navegar_web.dart';
import '../../widgets/barra.dart';
import '../../widgets/largura.dart';
import 'definicoes_gestao_screen.dart';
import 'horarios_gestao_screen.dart';
import 'marcacoes_gestao_screen.dart';
import 'servicos_gestao_screen.dart';
import 'staff_gestao_screen.dart';

class GestaoScreen extends StatelessWidget {
  const GestaoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: Barra(
        title: const Text('Gestão'),
        actions: const [
          _BotaoSair(),
          _BotaoDefinicoes(),
        ],
      ),
      body: Largura(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: const [
            _Atalho(
              icone: Icons.person,
              titulo: 'Profissionais',
              destino: StaffGestaoScreen(),
            ),
            SizedBox(height: 5),
            _Atalho(
              icone: Icons.spa,
              titulo: 'Serviços',
              destino: ServicosGestaoScreen(),
            ),
            SizedBox(height: 5),
            _Atalho(
              icone: Icons.schedule,
              titulo: 'Horários',
              destino: HorariosGestaoScreen(),
            ),
            SizedBox(height: 5),
            _Atalho(
              icone: Icons.event_note,
              titulo: 'Marcações',
              destino: MarcacoesGestaoScreen(),
            ),
          ],
        ),
      ),
    );
  }
}

class _BotaoSair extends StatelessWidget {
  const _BotaoSair();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Sair',
      onPressed: () async {
        await ClienteEstado.instancia.sair();
        abrirCaminho('/');
      },
      icon: const Icon(Icons.logout),
    );
  }
}

class _BotaoDefinicoes extends StatelessWidget {
  const _BotaoDefinicoes();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Definições',
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const DefinicoesGestaoScreen()),
        );
      },
      icon: const Icon(Icons.settings_outlined),
    );
  }
}

class _Atalho extends StatelessWidget {
  const _Atalho({required this.icone, required this.titulo, required this.destino});

  final IconData icone;
  final String titulo;
  final Widget destino;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icone),
        title: Text(titulo),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => destino));
        },
      ),
    );
  }
}

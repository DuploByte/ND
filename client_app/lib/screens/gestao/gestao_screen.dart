import 'package:flutter/material.dart';

import '../../estado/cliente_estado.dart';
import '../../util/navegar.dart' if (dart.library.html) '../../util/navegar_web.dart';
import '../../widgets/comando_menu.dart';
import 'definicoes_gestao_screen.dart';
import 'gestores_screen.dart';
import 'horarios_gestao_screen.dart';
import 'lembretes_screen.dart';
import 'marcacoes_distancia_screen.dart';
import 'marcacoes_gestao_screen.dart';
import 'painel_gestao.dart';
import 'servicos_gestao_screen.dart';
import 'staff_gestao_screen.dart';

class _Secao {
  const _Secao({required this.titulo, required this.icone, required this.ecra});

  final String titulo;
  final IconData icone;
  final Widget ecra;
}

const _secoes = <_Secao>[
  _Secao(titulo: 'Painel', icone: Icons.dashboard_outlined, ecra: PainelGestao()),
  _Secao(titulo: 'Marcações', icone: Icons.event_note_outlined, ecra: MarcacoesGestaoScreen()),
  _Secao(titulo: 'Profissionais', icone: Icons.person_outline, ecra: StaffGestaoScreen()),
  _Secao(titulo: 'Serviços', icone: Icons.spa_outlined, ecra: ServicosGestaoScreen()),
  _Secao(titulo: 'Horários', icone: Icons.schedule_outlined, ecra: HorariosGestaoScreen()),
  _Secao(titulo: 'Lembretes', icone: Icons.notifications_outlined, ecra: LembretesScreen()),
  _Secao(titulo: 'Emails da gestão', icone: Icons.admin_panel_settings_outlined, ecra: GestoresScreen()),
  _Secao(titulo: 'Site e domínio', icone: Icons.public, ecra: MarcacoesDistanciaScreen()),
  _Secao(titulo: 'Aparência', icone: Icons.palette_outlined, ecra: DefinicoesGestaoScreen(soAparencia: true)),
];

class GestaoScreen extends StatefulWidget {
  const GestaoScreen({super.key});

  @override
  State<GestaoScreen> createState() => _GestaoScreenState();
}

class _GestaoScreenState extends State<GestaoScreen> {
  final _andaime = GlobalKey<ScaffoldState>();
  final _navegador = GlobalKey<NavigatorState>();
  var _indice = 0;

  void _escolher(int indice) {
    setState(() => _indice = indice);
    _navegador.currentState?.pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => _secoes[indice].ecra),
      (route) => false,
    );
    _andaime.currentState?.closeDrawer();
  }

  Future<void> _sair() async {
    await ClienteEstado.instancia.sair();
    abrirCaminho('/');
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final largo = constraints.maxWidth >= 960;
        return ComandoMenu(
          abrir: largo ? null : () => _andaime.currentState?.openDrawer(),
          child: Scaffold(
            key: _andaime,
            drawer: largo ? null : Drawer(child: _menu(context)),
            body: Row(
              children: [
                if (largo)
                  SizedBox(
                    width: 268,
                    child: Material(
                      color: Theme.of(context).colorScheme.surfaceContainerLow,
                      child: _menu(context),
                    ),
                  ),
                Expanded(
                  child: Navigator(
                    key: _navegador,
                    initialRoute: '/',
                    onGenerateRoute: (settings) {
                      return MaterialPageRoute<void>(
                        settings: settings,
                        builder: (_) => _secoes[_indice].ecra,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _menu(BuildContext context) {
    final cor = Theme.of(context).colorScheme;
    final claro = Theme.of(context).brightness == Brightness.light;
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              children: [
                Image.asset(
                  claro ? 'assets/logo_preto.png' : 'assets/logo_branco.png',
                  height: 200,
                  filterQuality: FilterQuality.high,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 12),
                Text(
                  'Nature Derme',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  'gestão',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: cor.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (var i = 0; i < _secoes.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: _ItemMenu(
                      titulo: _secoes[i].titulo,
                      icone: _secoes[i].icone,
                      selecionado: i == _indice,
                      onTap: () => _escolher(i),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: _ItemMenu(
              titulo: 'Sair',
              icone: Icons.logout,
              selecionado: false,
              onTap: _sair,
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemMenu extends StatelessWidget {
  const _ItemMenu({
    required this.titulo,
    required this.icone,
    required this.selecionado,
    required this.onTap,
  });

  final String titulo;
  final IconData icone;
  final bool selecionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme;
    return Material(
      color: selecionado ? cor.primary.withValues(alpha: 0.12) : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(icone, color: selecionado ? cor.primary : cor.onSurfaceVariant),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    titulo,
                    style: TextStyle(
                      fontWeight: selecionado ? FontWeight.w700 : FontWeight.w500,
                      color: selecionado ? cor.primary : cor.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'comando_menu.dart';

class Barra extends StatelessWidget implements PreferredSizeWidget {
  const Barra({super.key, this.title, this.actions});

  final Widget? title;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final navegador = Navigator.maybeOf(context);
    final podeVoltar = navegador != null && navegador.canPop();
    final abrirMenu = ComandoMenu.maybeOf(context)?.abrir;
    return AppBar(
      automaticallyImplyLeading: false,
      leading: podeVoltar
          ? const SetaVoltar()
          : (abrirMenu == null
              ? null
              : IconButton(
                  tooltip: 'Menu',
                  onPressed: abrirMenu,
                  icon: const Icon(Icons.menu),
                )),
      title: title,
      actions: actions,
    );
  }
}

/// Seta no canto superior esquerdo. Só aparece quando há uma página anterior.
class SetaVoltar extends StatelessWidget {
  const SetaVoltar({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Voltar',
      onPressed: () => Navigator.of(context).maybePop(),
      icon: const Icon(Icons.arrow_back),
    );
  }
}

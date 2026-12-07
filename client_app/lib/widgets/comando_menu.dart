import 'package:flutter/widgets.dart';

/// Abre o menu da gestão no telemóvel. No ecrã largo o menu já está visível.
class ComandoMenu extends InheritedWidget {
  const ComandoMenu({super.key, required this.abrir, required super.child});

  final VoidCallback? abrir;

  static ComandoMenu? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ComandoMenu>();
  }

  @override
  bool updateShouldNotify(ComandoMenu oldWidget) => abrir != oldWidget.abrir;
}

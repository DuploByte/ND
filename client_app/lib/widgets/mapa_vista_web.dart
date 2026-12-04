import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:web/web.dart';

import '../local_clinica.dart';

class VistaMapa extends StatefulWidget {
  const VistaMapa({super.key});

  @override
  State<VistaMapa> createState() => _VistaMapaState();
}

class _VistaMapaState extends State<VistaMapa> {
  static var _registado = false;

  @override
  void initState() {
    super.initState();
    if (_registado) return;
    _registado = true;
    final origem = LocalClinica.mapaEmbutido;
    ui_web.platformViewRegistry.registerViewFactory('mapa-nd', (int viewId) {
      return HTMLIFrameElement()
        ..src = origem
        ..style.border = '0'
        ..style.width = '100%'
        ..style.height = '100%'
        ..title = 'Mapa da Nature Derme';
    });
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 210,
      child: HtmlElementView(viewType: 'mapa-nd'),
    );
  }
}

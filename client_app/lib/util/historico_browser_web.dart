import 'dart:js_interop';

import 'package:flutter/widgets.dart';
import 'package:web/web.dart';

class HistoricoBrowser extends NavigatorObserver {
  bool _aSincronizar = false;
  bool _ignorarHistorico = false;

  static HistoricoBrowser? emUso;

  HistoricoBrowser() {
    emUso = this;
    window.addEventListener(
      'popstate',
      ((Event event) {
        if (_aSincronizar) {
          _aSincronizar = false;
          event.stopImmediatePropagation();
          return;
        }
        final nav = navigator;
        if (nav == null || !nav.mounted || !nav.canPop()) return;
        event.stopImmediatePropagation();
        _aSincronizar = true;
        nav.pop();
        _aSincronizar = false;
      }).toJS,
      true.toJS,
    );
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (previousRoute == null) return;
    window.history.pushState('nd'.toJS, '', window.location.href);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (_aSincronizar || _ignorarHistorico) return;
    _aSincronizar = true;
    window.history.back();
  }

  void voltar(NavigatorState navegador) {
    var saltos = 0;
    _ignorarHistorico = true;
    navegador.popUntil((route) {
      if (route.isFirst) return true;
      saltos++;
      return false;
    });
    _ignorarHistorico = false;
    if (saltos == 0) return;
    _aSincronizar = true;
    window.history.go(-saltos);
  }
}

void voltarAoInicio(NavigatorState navegador) {
  final historico = HistoricoBrowser.emUso;
  if (historico == null) {
    navegador.popUntil((route) => route.isFirst);
    return;
  }
  historico.voltar(navegador);
}

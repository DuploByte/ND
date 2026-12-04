import 'package:flutter/widgets.dart';

class HistoricoBrowser extends NavigatorObserver {}

void voltarAoInicio(NavigatorState navegador) {
  navegador.popUntil((route) => route.isFirst);
}

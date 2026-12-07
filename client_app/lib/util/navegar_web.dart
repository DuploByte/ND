import 'package:web/web.dart';

void abrirCaminho(String caminho) {
  var atual = window.location.pathname;
  if (atual.length > 1 && atual.endsWith('/')) {
    atual = atual.substring(0, atual.length - 1);
  }
  if (atual == caminho) return;
  window.location.replace(caminho);
}

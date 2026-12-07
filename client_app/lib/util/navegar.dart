import 'chave_navegador.dart';

/// Na janela Windows troca de ecrã. No browser, navegar_web.dart abre o endereço.
void abrirCaminho(String caminho) {
  final nav = chaveNavegador.currentState;
  if (nav == null) return;
  nav.pushNamedAndRemoveUntil(caminho, (route) => false);
}

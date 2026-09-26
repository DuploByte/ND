class AgendaException implements Exception {
  AgendaException(this.mensagem, {this.estadoHttp = 400});

  final String mensagem;
  final int estadoHttp;

  @override
  String toString() => mensagem;
}

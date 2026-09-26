import '../data/agenda_exception.dart';

/// Aceita "192.168.1.10:8080" ou um URL completo e devolve a origem http(s).
String? normalizarUrlAgenda(String entrada) {
  var url = entrada.trim();
  if (url.isEmpty) return null;
  if (!url.contains('://')) {
    url = 'http://$url';
  }
  final uri = Uri.tryParse(url);
  if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
    throw AgendaException('Endereço inválido. Exemplo: 192.168.1.10:8080');
  }
  if (uri.scheme != 'http' && uri.scheme != 'https') {
    throw AgendaException('O endereço tem de começar por http://');
  }
  return uri.origin;
}

/// Endereço https estável, o que os telemóveis usam em qualquer sítio.
String? normalizarUrlPublico(String entrada) {
  final base = normalizarUrlAgenda(entrada);
  if (base == null) return null;
  final uri = Uri.parse(base);
  if (uri.scheme == 'https') return uri.origin;
  return uri.replace(scheme: 'https').origin;
}

import '../models/marcacao.dart';
import 'calendario_acao.dart' if (dart.library.html) 'calendario_acao_web.dart';

class CalendarioService {
  static Future<void> adicionar(Marcacao marcacao) => adicionarAoCalendario(marcacao);
}

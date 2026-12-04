import 'package:path_provider/path_provider.dart';

import '../site/ambiente.dart';

Future<String> pastaDadosApp() async {
  if (AmbienteSite.ativo) return AmbienteSite.pastaDados;
  final pasta = await getApplicationSupportDirectory();
  return pasta.path;
}

import 'dart:io';

import 'package:path/path.dart' as p;

import '../site/ambiente.dart';

Future<String> pastaDadosApp() async {
  if (AmbienteSite.ativo) return AmbienteSite.pastaDados;
  if (Platform.isWindows) {
    final roaming = Platform.environment['APPDATA'];
    if (roaming != null && roaming.isNotEmpty) {
      return p.join(roaming, 'pt.naturederme', 'Nature Derme');
    }
  }
  final home = Platform.environment['HOME'] ?? Platform.environment['USERPROFILE'];
  if (home != null && home.isNotEmpty) {
    return p.join(home, '.local', 'share', 'naturederme');
  }
  return Directory.current.path;
}

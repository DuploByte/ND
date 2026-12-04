import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

String salNovo() => _aleatorio(16);

String tokenNovo() => _aleatorio(32);

String hashSenha(String senha, String sal) {
  return sha256.convert(utf8.encode('$sal:$senha')).toString();
}

String _aleatorio(int bytes) {
  final aleatorio = Random.secure();
  final dados = List<int>.generate(bytes, (_) => aleatorio.nextInt(256));
  return base64Url.encode(dados);
}

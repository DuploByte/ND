import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:shelf/shelf.dart';

Future<Response> servirSite(Request request) async {
  final caminho = request.url.path;
  final raiz = await pastaDoSite();
  if (caminho.isEmpty || caminho == 'admin' || caminho == 'clientes' || caminho == 'index.html') {
    return _pagina(raiz);
  }
  if (raiz == null || caminho.contains('..')) {
    return Response.notFound('Não encontrado.');
  }
  final ficheiro = File(p.normalize(p.join(raiz, caminho)));
  if (!p.isWithin(raiz, ficheiro.path)) {
    return Response.notFound('Não encontrado.');
  }
  if (!await ficheiro.exists() || !await ficheiro.parent.exists()) {
    return Response.notFound('Não encontrado.');
  }
  final bytes = await ficheiro.readAsBytes();
  return Response.ok(bytes, headers: {
    'content-type': _tipo(ficheiro.path),
    'cache-control': 'no-cache',
  });
}

Future<String?> pastaDoSite() async {
  final definida = Platform.environment['ND_WEB_ROOT']?.trim();
  final candidatos = <String>[
    if (definida != null && definida.isNotEmpty) definida,
    p.join(Directory.current.path, 'build', 'web'),
    p.join(File(Platform.resolvedExecutable).parent.path, 'data', 'web'),
  ];
  var dir = Directory.current;
  for (var i = 0; i < 6; i++) {
    candidatos.add(p.join(dir.path, 'build', 'web'));
    candidatos.add(p.join(dir.path, 'client_app', 'build', 'web'));
    final pai = dir.parent;
    if (pai.path == dir.path) break;
    dir = pai;
  }
  for (final candidato in candidatos) {
    if (await File(p.join(candidato, 'index.html')).exists()) return candidato;
  }
  return null;
}

Future<Response> _pagina(String? raiz) async {
  if (raiz == null) {
    return Response.ok(
      '''
<!DOCTYPE html>
<html lang="pt">
<head><meta charset="utf-8"><title>Nature Derme</title></head>
<body style="font-family: sans-serif; padding: 32px;">
<p>O site ainda está a ser preparado neste computador.</p>
</body>
</html>
''',
      headers: {'content-type': 'text/html; charset=utf-8'},
    );
  }
  final bytes = await File(p.join(raiz, 'index.html')).readAsBytes();
  return Response.ok(bytes, headers: {
    'content-type': 'text/html; charset=utf-8',
    'cache-control': 'no-cache',
  });
}

String _tipo(String caminho) {
  final ext = p.extension(caminho).toLowerCase();
  return switch (ext) {
    '.html' => 'text/html; charset=utf-8',
    '.js' => 'application/javascript; charset=utf-8',
    '.mjs' => 'application/javascript; charset=utf-8',
    '.json' => 'application/json; charset=utf-8',
    '.css' => 'text/css; charset=utf-8',
    '.wasm' => 'application/wasm',
    '.png' => 'image/png',
    '.jpg' || '.jpeg' => 'image/jpeg',
    '.svg' => 'image/svg+xml',
    '.ico' => 'image/x-icon',
    '.otf' => 'font/otf',
    '.ttf' => 'font/ttf',
    '.woff' => 'font/woff',
    '.woff2' => 'font/woff2',
    '.bin' => 'application/octet-stream',
    '.symbols' => 'text/plain; charset=utf-8',
    _ => 'application/octet-stream',
  };
}

bool pedidoDeApi(String caminho) {
  return caminho == 'booking' ||
      caminho.startsWith('booking/') ||
      caminho.startsWith('admin/');
}

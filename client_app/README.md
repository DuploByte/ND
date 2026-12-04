# Nature Derme — site

Site de marcações (Flutter web + API Dart). Ver o [README na raiz](../README.md).

```bash
flutter pub get
flutter build web --release --pwa-strategy=none
ND_SITE=1 ND_DATA_DIR=./data dart run bin/servidor.dart
```

Abre no Chrome em `http://127.0.0.1:8080`. É um site normal, sem instalar app.

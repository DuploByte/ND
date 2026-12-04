# Nature Derme

Agenda de marcações da Nature Derme. **É um site**, não uma app da Play Store nem da App Store.

Os clientes marcam em `/clientes`. A gestão entra em `/admin`. Os dados e os lembretes por email correm no servidor.

## Correr em casa (teste)

Precisas do [Flutter](https://docs.flutter.dev/get-started/install).

```bash
cd client_app
flutter pub get
flutter build web --release --pwa-strategy=none
```

O `--pwa-strategy=none` evita o “instalar app” do Chrome. O site abre só no browser.

No PowerShell:

```powershell
$env:ND_SITE="1"
$env:ND_DATA_DIR="$PWD\data"
$env:ND_GESTOR_NOME="Gestão"
$env:ND_GESTOR_EMAIL="teu@email.com"
$env:ND_GESTOR_TELEFONE="912345678"
$env:ND_GESTOR_SENHA="palavra-passe"
dart run bin/servidor.dart
```

Abre no Chrome: [http://127.0.0.1:8080](http://127.0.0.1:8080).

A primeira conta de gestão só é criada se ainda não existir e se definires as variáveis `ND_GESTOR_*`.

## Correr no VPS (produção)

1. Compra o domínio (ex.: `naturederme.pt`) e um VPS pequeno (Hetzner ou PTisp VPS).
2. No servidor, instala Flutter (ou usa o Docker deste repositório).
3. Copia o projeto, constrói o site e arranca o servidor com `ND_SITE=1`.
4. Aponta o DNS do domínio para o IP do VPS.
5. Põe o Nginx (ou Caddy) à frente com HTTPS (Let’s Encrypt).

Variáveis úteis:

| Variável | Função |
| --- | --- |
| `ND_SITE=1` | Modo site no servidor |
| `ND_DATA_DIR` | Pasta da base de dados (`nd.db`) e `definicoes.json` |
| `ND_WEB_ROOT` | Pasta do `flutter build web` (opcional) |
| `PORT` | Porta HTTP (predefinição 8080) |
| `ND_URL` | URL pública, ex. `https://naturederme.pt` |
| `ND_GESTOR_*` | Primeira conta de gestão (só no primeiro arranque) |
| `ND_SMTP_EMAIL` / `ND_SMTP_SENHA` | Email dos lembretes |
| `ND_SMTP_SERVICO` | `gmail`, `outlook` ou `outro` |
| `ND_SMTP_HOST` / `ND_SMTP_PORTA` | Só se `ND_SMTP_SERVICO=outro` |

Exemplos em `deploy/`.

### Docker

```bash
cd client_app
docker build -t naturederme .
docker run -d --name naturederme -p 8080:8080 \
  -e ND_SITE=1 \
  -e ND_URL=https://naturederme.pt \
  -e ND_GESTOR_NOME="Gestão" \
  -e ND_GESTOR_EMAIL="teu@email.com" \
  -e ND_GESTOR_TELEFONE="912345678" \
  -e ND_GESTOR_SENHA="palavra-passe" \
  -v naturederme-data:/data \
  naturederme
```

O PC da clínica **não** precisa de ficar ligado. O ngrok deixa de ser preciso.

## O que o Tiago ainda tem de fazer

Estes passos são conta e dinheiro teus; o código não os faz por ti:

1. Registar o domínio `.pt` (ex. [PTisp](https://ptisp.pt/)).
2. Criar o VPS e anotar o IP.
3. No DNS do domínio, criar um registo **A** (e se quiseres `www`) a apontar para esse IP.
4. No VPS, instalar o site (Docker ou `dart run bin/servidor.dart`) e o proxy com certificado HTTPS.
5. Criar a conta de gestão (variáveis `ND_GESTOR_*` no primeiro arranque) e configurar o email dos lembretes nas definições ou com `ND_SMTP_*`.

## Pastas

- `client_app/` — site (Flutter web) + API + servidor
- `client_app/bin/servidor.dart` — arranque no VPS
- `deploy/` — Nginx e systemd de exemplo

As pastas `android/`, `ios/` e `windows/` existem por causa do Flutter; **não** é para publicar app. O produto é o site.

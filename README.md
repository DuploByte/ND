# Nature Derme

Agenda de marcações para a Nature Derme, em Flutter. A gestão corre no Windows. A marcação corre no telemóvel (Android ou iPhone).

Os dados ficam no computador da clínica. Não há mensalidade nem servidor pago.

## Gestão (Windows)

1. Abre a app e entra em **Gestão** (na primeira vez escolhes um PIN).
2. Cria os **profissionais**, os **serviços** e, em cada profissional, os serviços que faz.
3. Define os **horários** de trabalho.
4. As marcações aparecem em **Marcações**.
5. Em **Marcações de qualquer sítio**, cola o token e o domínio grátis do ngrok (conta gratuita em ngrok.com) e liga **Aceitar marcações na internet**.

O computador tem de ficar ligado para os clientes conseguirem marcar. O plano gratuito do ngrok chega para uma agenda pequena.

## Marcação (telemóvel)

A app usa o endereço público guardado quando ligas a internet no Windows. Instala de novo a app no telemóvel depois disso.

O cliente escolhe serviço, profissional e hora. Nome, telefone e email são obrigatórios. Funciona em qualquer sítio, desde que o computador da clínica esteja ligado.

Depois de confirmar uma marcação, a app pode:

- abrir o calendário do dispositivo, com um lembrete 24 horas antes
- abrir o WhatsApp ou o SMS do cliente com o aviso já escrito
- partilhar essa mensagem

## Correr

```bash
cd client_app
flutter pub get
flutter run -d windows
```

No Android: `flutter run -d android`.

A base de dados fica na pasta de dados da app (`nd.db`), fora deste repositório.

## Pastas antigas

`backend/` e `admin_app/` são a versão anterior em Python (API e janela de gestão). A app que se usa agora é só `client_app`.

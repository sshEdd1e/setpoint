# SetPoint 🎾

Sistema web para **agendamento de quadras de tênis**, desenvolvido em **Flutter (Web)** com **Firebase**, como trabalho prático da disciplina **CSI405 – Gerência de Projetos de Software** (UFOP/DECSI, 2026/2, Prof. Igor Muzetti Pereira).

**Equipe:** Edson Paschoal Neto · Erick Yuri Coura Paiva Rodrigues · Gabriel Soares Avelino · Iasmin Lessa Ghirlinzone · Vitor Gomes Ferreira

## Funcionalidades

**Cliente (sem conta e sem login)**
- Consulta as quadras disponíveis e os horários livres (próximos 14 dias).
- Agenda um horário de **1 hora** informando **nome completo e telefone**.
- No máximo **2 horários por dia** por telefone.
- Consulta e cancela as reservas feitas no próprio navegador ("Minhas reservas").

**Proprietário do espaço (com login)**
- Login exclusivo.
- Cadastra, edita, exclui e **disponibiliza/indisponibiliza** quadras.
- Consulta os agendamentos por dia e pode cancelá-los.
- Gera **relatório de locações por período**, identificando os clientes (com exportação CSV).

## Como executar

Pré-requisito: [Flutter](https://docs.flutter.dev/get-started/install) (canal *stable*) com suporte a web.

```bash
flutter pub get
flutter run -d chrome
```

Por padrão o app roda em **modo demonstração**: os dados ficam no armazenamento do navegador, com quadras e reservas fictícias, sem precisar de Firebase.

- Login do proprietário no modo demonstração: `admin@setpoint.app` / `setpoint123`
  (credenciais fictícias, só existem no modo local; podem ser trocadas com `--dart-define=LOCAL_OWNER_EMAIL=...` e `--dart-define=LOCAL_OWNER_PASSWORD=...`).

### Modo Firebase

1. Crie um projeto no [console do Firebase](https://console.firebase.google.com/) (plano gratuito Spark) e adicione um **app Web**.
2. Em *Authentication*, ative os provedores **E-mail/senha** e **Anônimo**.
3. Crie o **Cloud Firestore** e publique as regras de `firestore.rules`
   (`firebase deploy --only firestore:rules` ou cole no console).
4. Em *Authentication*, crie o usuário do proprietário. No Firestore, crie o documento `owners/{uid-do-proprietário}` com o campo `email`.
5. Copie `firebase.env.example.json` para `firebase.env.json` e preencha com as chaves do app web (este arquivo **não** vai para o Git).
6. Rode:

```bash
flutter run -d chrome --dart-define-from-file=firebase.env.json
```

### Publicação (Firebase Hosting)

```bash
flutter build web --release --dart-define-from-file=firebase.env.json
firebase deploy --only hosting
```

## Testes

```bash
flutter analyze
flutter test
```

O GitHub Actions (`.github/workflows/ci.yml`) roda análise, testes e build web a cada push.

## Arquitetura

Padrão **Controller-Service-Repository** (RNF05):

```
lib/
├── core/        # tema, rotas, formatação e validações
├── models/      # Court (quadra) e Booking (agendamento)
├── data/        # contratos dos repositórios + implementações local e Firebase
├── services/    # regras de negócio (BookingRules, BookingService, RentalReport)
├── screens/     # telas do cliente e do proprietário
└── widgets/     # componentes reutilizáveis
```

Regras de negócio principais:

| Regra | Onde é garantida |
|-------|------------------|
| Agendamento de 1 hora | `BookingRules.slotDurationHours` |
| Máx. 2 horários/dia por telefone | `BookingService.book` + transação no Firestore + `firestore.rules` |
| Sem reserva duplicada no mesmo horário | documento `slots/{quadra_data_hora}` criado em transação |
| Dados pessoais só para o proprietário | `firestore.rules` (coleção `bookings`) |

## Documentação do projeto

Os artefatos de gerenciamento (PMBOK) estão em [`docs/`](docs/).

## Licença

[MIT](LICENSE)

# Documento de Requisitos – SetPoint

**Versão:** 1.0 · **Data:** 04/12/2026
**Base:** Documento de Visão v1.1 e enunciado do trabalho prático CSI405 2026/2

## 1. Objetivo e escopo

Este documento especifica os requisitos funcionais (RF), não funcionais (RNF) e as regras de negócio (RN) do SetPoint, sistema web de agendamento de quadras de tênis. Ele é a referência para a EAP (pacotes 1.3, 1.4 e 1.5), para o plano de testes (Plano de Qualidade) e para a aceitação do produto.

**Dentro do escopo (MVP):** consulta e agendamento pelo cliente sem login; gestão de quadras, consulta de agendamentos e relatórios pelo proprietário; modo demonstração; publicação web.
**Fora do escopo:** pagamento on-line, avaliações de usuários, notificações por e-mail/SMS/WhatsApp, aplicativo móvel nativo, integração com plataformas externas (ex.: LetzPlay), múltiplos estabelecimentos.

## 2. Atores

| Ator | Descrição | Autenticação |
|------|-----------|--------------|
| Cliente | Pessoa que deseja jogar e reservar uma quadra | Nenhuma (login anônimo transparente, sem cadastro) |
| Proprietário | Dono/gestor do espaço | E-mail e senha |

## 3. Regras de negócio

| ID | Regra |
|----|-------|
| RN01 | Cada agendamento corresponde a **1 hora cheia** (ex.: 08:00–09:00). |
| RN02 | Um mesmo **telefone** pode ter no máximo **2 agendamentos ativos por dia**. |
| RN03 | Uma quadra não pode ter dois agendamentos ativos na mesma data e hora. |
| RN04 | Não é possível agendar horários que já começaram nem datas passadas. |
| RN05 | Agendamentos são permitidos para hoje e para os próximos **14 dias**. |
| RN06 | Somente quadras **disponibilizadas** (ativas) aparecem para o cliente. |
| RN07 | Para agendar, o cliente informa **nome completo** (nome e sobrenome) e **telefone com DDD** (10 ou 11 dígitos). |
| RN08 | Uma quadra com agendamentos futuros ativos não pode ser excluída (pode ser desativada). |
| RN09 | O cliente só pode cancelar as próprias reservas e antes do horário de início; o proprietário pode cancelar qualquer reserva. |
| RN10 | O valor da locação é o valor/hora da quadra no momento da reserva (registrado para relatórios). |

## 4. Requisitos funcionais

| ID | Requisito | Ator | Prioridade | História | Regras |
|----|-----------|------|------------|----------|--------|
| RF01 | Listar as quadras disponíveis com nome, tipo de piso, valor/hora e horário de funcionamento | Cliente | Essencial | H6 | RN06 |
| RF02 | Exibir os horários de uma quadra por data, indicando livre, ocupado ou encerrado | Cliente | Essencial | H6 | RN01, RN03, RN04, RN05 |
| RF03 | Agendar um horário livre informando nome completo e telefone, sem conta e sem login | Cliente | Essencial | H5, H6 | RN01–RN05, RN07, RN10 |
| RF04 | Exibir confirmação com quadra, data, horário, código e valor da reserva | Cliente | Essencial | H6 | — |
| RF05 | Impedir reservas simultâneas do mesmo horário, avisando o cliente | Sistema | Essencial | H6 | RN03 |
| RF06 | Listar as reservas feitas no navegador do cliente e permitir cancelá-las | Cliente | Importante | H1 | RN09 |
| RF07 | Autenticar o proprietário por e-mail e senha, com mensagem de erro em caso de falha | Proprietário | Essencial | H3 | — |
| RF08 | Restringir o painel do proprietário a usuários autenticados com papel de proprietário | Sistema | Essencial | H3 | — |
| RF09 | Cadastrar e editar quadra (nome, tipo de piso, valor/hora, abertura, fechamento, descrição) | Proprietário | Essencial | H8 | — |
| RF10 | Disponibilizar/indisponibilizar uma quadra para agendamento | Proprietário | Essencial | H8 | RN06 |
| RF11 | Excluir quadra com confirmação | Proprietário | Importante | H2 | RN08 |
| RF12 | Consultar os agendamentos de um dia, com cliente e telefone, e cancelá-los | Proprietário | Essencial | H4 | RN09 |
| RF13 | Gerar relatório de locações por período (e opcionalmente por quadra), com total, receita estimada, clientes (quantidade e valor) e detalhamento | Proprietário | Essencial | H7 | RN10 |
| RF14 | Exportar o relatório em CSV | Proprietário | Desejável | H7 | — |
| RF15 | Encerrar a sessão do proprietário (logout) | Proprietário | Importante | H3 | — |

## 5. Requisitos não funcionais

| ID | Categoria (ISO/IEC 25010) | Requisito | Critério de aceitação / métrica |
|----|---------------------------|-----------|---------------------------------|
| RNF01 | Usabilidade | Interface em português, com fluxo de reserva em no máximo 3 passos (quadra → horário → dados) | Usuário novo conclui uma reserva em < 3 min (teste de usabilidade com ≥ 5 pessoas; nota SUS ≥ 70) |
| RNF02 | Segurança | Controle de acesso por papel com Firestore Security Rules; escrita em quadras apenas pelo proprietário | 100% dos casos de teste de autorização aprovados |
| RNF03 | Portabilidade | Aplicação web responsiva para Chrome, Edge, Firefox e Safari atuais, em telas de 360 px a 1920 px | Checklist de compatibilidade aprovado nos 4 navegadores |
| RNF04 | Eficiência | Carregamento da grade de horários e confirmação de reserva | < 3 s em conexão estável (medido no navegador) |
| RNF05 | Manutenibilidade | Arquitetura Controller-Service-Repository; regras de negócio isoladas e testáveis | `flutter analyze` sem erros; testes automatizados cobrindo RN01–RN09 |
| RNF06 | Confiabilidade/Fuso | Datas e horas da quadra no fuso de Brasília; carimbos de criação em UTC | Testes de formatação e de horários passados aprovados |
| RNF07 | Confiabilidade | Disponibilidade ≥ 99% das 06:00 às 23:00 | Hospedagem e banco gerenciados pelo Firebase; modo demonstração como contingência |
| RNF08 | Privacidade (LGPD) | Nome e telefone acessíveis somente ao proprietário e ao próprio cliente; finalidade informada no formulário | Regras do Firestore negam leitura de `bookings` a terceiros; disponibilidade lida de `slots`, sem dados pessoais |
| RNF09 | Integridade | Reserva, trava de horário e contador diário gravados de forma atômica | Teste de concorrência (dois navegadores) não gera duplicidade |

## 6. Rastreabilidade

| Requisito | EAP | Atividade do cronograma | Verificação |
|-----------|-----|-------------------------|-------------|
| RF01, RF02 | 1.3.2 | A14 | `widget_test.dart`, `booking_rules_test.dart`, BDD P6 |
| RF03, RF04 | 1.3.2 / 1.4.4 | A15, A11 | `booking_service_test.dart`, `widget_test.dart`, BDD P5/A5/P6 |
| RF05 | 1.4.4 | A11 | `booking_service_test.dart` (duplicidade), teste manual com 2 navegadores (BDD A6) |
| RF06 | 1.3.3 | A16 | `booking_service_test.dart`, BDD P1/A1 |
| RF07, RF08, RF15 | 1.3.4 / 1.4.2 | A17, A09 | `widget_test.dart`, `booking_service_test.dart`, BDD P3/A3a |
| RF09–RF11 | 1.3.4 | A18 | `booking_service_test.dart`, BDD P2/A2a/A2b/A3b |
| RF12 | 1.3.5 | A19 | BDD P4/A4 |
| RF13, RF14 | 1.3.5 | A20 | `report_service_test.dart`, BDD P7/A7 |
| RNF02, RNF08 | 1.4.3 | A10, A23 | revisão das `firestore.rules` + testes de autorização |
| RNF01 | 1.5.4 | A24 | teste de usabilidade |

## 7. Modelo de dados (Cloud Firestore)

| Coleção | Campos | Acesso |
|---------|--------|--------|
| `courts/{id}` | name, surface, description, pricePerHour, openHour, closeHour, active | leitura pública; escrita do proprietário |
| `bookings/{id}` | courtId, courtName, date (`yyyy-MM-dd`), hour, clientName, clientPhone, clientKey, price, status, createdAtMs | proprietário e o próprio cliente |
| `slots/{courtId_date_hour}` | courtId, date, hour, bookingId, clientKey | leitura pública (sem dados pessoais) |
| `dailyLimits/{telefone_data}` | count, date | usuários autenticados; `count` ≤ 2 |
| `owners/{uid}` | email | o próprio proprietário |

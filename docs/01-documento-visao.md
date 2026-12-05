# Documento de Visão – SetPoint

**Versão:** 1.1 · **Data:** 04/12/2026
**Projeto:** SetPoint – Sistema web de agendamento de quadras de tênis
**Disciplina:** CSI405 – Gerência de Projetos de Software (UFOP/DECSI) · Prof. Igor Muzetti Pereira

## Histórico da revisão

| Data | Versão | Descrição | Autor |
|------|--------|-----------|-------|
| 15/09/2026 | 0.1 | Estrutura inicial, Introdução, Oportunidade de Negócio e Declaração do Problema | Iasmin Lessa Ghirlinzone |
| 22/09/2026 | 0.3 | Primeiras histórias de usuário e requisitos não funcionais preliminares | Gabriel Soares Avelino |
| 29/09/2026 | 0.5 | Cenários de teste em formato BDD | Vitor Gomes Ferreira |
| 06/10/2026 | 0.8 | Consolidação e linha de base do escopo | Erick Yuri Coura Paiva Rodrigues |
| 18/10/2026 | 1.0 | Seção 3 (Perspectiva, Premissas, Restrições, Licença MIT) e história 7 | Edson Paschoal Neto |
| 04/12/2026 | 1.1 | **Alinhamento ao enunciado:** aplicação **web** (Flutter Web) em vez de móvel; cliente **sem conta/login** (nome + telefone); limite de 2 horários/dia; relatórios por período; avaliações adiadas; transações do Firestore no lugar de Cloud Functions | Iasmin Lessa Ghirlinzone |

> **Por que a revisão 1.1?** O enunciado do trabalho exige aplicação **Web em Flutter** e que o cliente **não precise criar conta nem fazer login**. A versão 1.0 previa app móvel (Android/iOS) e cadastro de usuário comum (antiga história 5). A mudança foi tratada como **solicitação de mudança** (ver Plano de Riscos, R10) e propagada para requisitos, EAP, cronograma e custos.

## 1. Introdução

Este documento apresenta a visão do **SetPoint**, um sistema web para agendamento de quadras de tênis. O sistema permite que clientes consultem quadras e horários livres e façam reservas de 1 hora informando apenas nome completo e telefone, e oferece ao proprietário do espaço um painel para gerenciar quadras, consultar agendamentos e gerar relatórios de locações.

O sistema é desenvolvido em **Flutter (Web)**, com **Firebase** (Authentication e Cloud Firestore) como backend gerenciado. Este documento serve de referência para planejamento, desenvolvimento, testes e homologação.

### 1.1 Objetivo

Coletar, analisar e definir as necessidades e as funcionalidades de alto nível do SetPoint, estabelecendo a base do escopo do projeto.

### 1.2 Visão geral do documento

A Seção 2 contextualiza a oportunidade e o problema; a Seção 3 descreve o produto, premissas, restrições e licença; a Seção 4 traz as histórias de usuário e os cenários de teste; a Seção 5 resume os requisitos não funcionais (detalhados no Documento de Requisitos).

## 2. Posicionamento

### 2.1 Oportunidade de negócio

Quadras de tênis sofrem com superlotação nos horários de pico e ociosidade nos demais. O agendamento manual (telefone, caderno, mensagens) gera conflitos e retrabalho. Um sistema web simples, acessível de qualquer navegador e sem exigir cadastro do cliente, reduz atritos e dá ao proprietário controle e informação sobre o uso das quadras.

### 2.2 Declaração do problema

| | |
|---|---|
| **O problema de** | dificuldade no controle de ocupação, conflitos de horários e morosidade no agendamento manual |
| **afeta** | os clientes (praticantes de tênis) e o proprietário do espaço |
| **cujo impacto é** | deslocamentos desnecessários, horários duplicados, quadras ociosas e retrabalho administrativo |
| **uma solução bem-sucedida seria** | um sistema web que mostre horários livres em tempo real, permita reservar sem cadastro e ofereça ao proprietário um painel com quadras, agendamentos e relatórios |

### 2.3 Partes interessadas e usuários

| Parte interessada | Papel | Necessidades principais |
|-------------------|-------|-------------------------|
| **Cliente** | usuário sem login | ver quadras e horários livres; reservar rápido; não criar conta; cancelar se precisar |
| **Proprietário do espaço** | usuário com login | cadastrar e disponibilizar quadras; ver agendamentos; relatórios por período com clientes |
| Professor da disciplina | patrocinador/avaliador | artefatos de gerência coerentes e protótipo funcional |
| Equipe de projeto (5 integrantes) | executores | escopo claro, prazo viável, divisão justa do trabalho |

## 3. Visão geral do produto

### 3.1 Perspectiva do produto

O SetPoint é um sistema **autônomo**, acessado pelo navegador (desktop ou celular), desenvolvido em Flutter Web e integrado ao Firebase:

- **Firebase Authentication** – login do proprietário (e-mail/senha) e login **anônimo e invisível** do cliente, usado apenas para que ele veja as próprias reservas sem criar conta;
- **Cloud Firestore** – persistência de quadras e reservas; **transações** garantem que um horário não seja reservado duas vezes e que o limite diário seja respeitado;
- **Firestore Security Rules** – controle de acesso por papel;
- **Firebase Hosting** – publicação da versão web.

O sistema também possui um **modo demonstração** (dados no navegador), que permite apresentar e testar o protótipo mesmo sem conexão com o Firebase.

### 3.2 Premissas

1. **Plataforma:** aplicação web responsiva, acessada por navegadores atuais (Chrome, Edge, Firefox, Safari).
2. **Cliente sem cadastro:** o cliente informa nome completo e telefone a cada reserva; não há senha.
3. **Identificação do cliente:** o limite de 2 horários por dia é aplicado **por telefone**; "Minhas reservas" mostra as reservas feitas **no mesmo navegador**.
4. **Duração e grade:** cada horário tem 1 hora cheia (ex.: 08:00–09:00), dentro do horário de funcionamento de cada quadra (padrão 06:00–23:00).
5. **Antecedência:** reservas para hoje e os próximos 14 dias; horários que já começaram não podem ser reservados.
6. **Pagamento:** realizado no local; o sistema apenas registra o valor por hora para relatórios.
7. **Cancelamento:** o cliente pode cancelar a própria reserva antes do horário; o proprietário pode cancelar qualquer reserva. Reagendar = cancelar e reservar de novo.
8. **Proprietário único:** o(s) proprietário(s) são cadastrados manualmente no Firebase pela equipe.
9. **Exclusão de quadra:** bloqueada se houver reservas futuras ativas (o proprietário pode desativá-la).
10. **Avaliações de usuários adiadas:** previstas inicialmente, foram retiradas do MVP conforme o plano de contingência do cronograma (primeiro item a adiar em caso de atraso).
11. **Cloud Functions não utilizadas:** exigem o plano pago (Blaze); as regras de concorrência foram implementadas com transações do Firestore + Security Rules, mantendo o orçamento de infraestrutura previsto.
12. **Conectividade:** usuários e proprietário possuem acesso à internet durante o uso.
13. **Equipe e ferramentas:** 5 integrantes, 10 h/semana cada, ferramentas gratuitas (VS Code, GitHub, Trello, Figma, GanttProject).

### 3.3 Restrições

- **Tecnologia:** front-end obrigatoriamente em Flutter/Dart (Web); backend em serviços do Firebase (plano gratuito Spark).
- **Prazo:** entrega do trabalho em **06/12/2026**; apresentações em 11/12 e 15/12/2026.
- **Equipe:** executado exclusivamente pelos 5 integrantes do grupo.
- **Concorrência de horários:** não pode haver duas reservas ativas para a mesma quadra no mesmo horário.
- **LGPD:** nome e telefone dos clientes só podem ser vistos pelo proprietário e pelo próprio cliente.

### 3.4 Licença

Código aberto sob **Licença MIT**, sem garantia de suporte comercial.

### 3.5 Funcionalidades de alto nível

| # | Funcionalidade | Usuário |
|---|----------------|---------|
| F1 | Consultar quadras disponíveis | Cliente |
| F2 | Consultar horários livres por data | Cliente |
| F3 | Agendar 1 hora informando nome e telefone (máx. 2/dia) | Cliente |
| F4 | Consultar e cancelar as próprias reservas | Cliente |
| F5 | Login do proprietário | Proprietário |
| F6 | Cadastrar, editar, excluir e disponibilizar quadras | Proprietário |
| F7 | Consultar e cancelar agendamentos | Proprietário |
| F8 | Relatório de locações por período, com clientes | Proprietário |

## 4. Requisitos funcionais

### 4.1 Histórias de usuário

**História 1** – Como **cliente**, quero visualizar minhas reservas, para cancelá-las ou reagendá-las.
**História 2** – Como **proprietário**, quero acessar o cadastro da quadra, para excluí-la do sistema quando necessário.
**História 3** – Como **proprietário**, quero ter um login exclusivo, para gerenciar minhas quadras.
**História 4** – Como **proprietário**, quero visualizar todas as reservas, para gerenciar o uso das quadras.
**História 5 (revisada)** – Como **cliente**, quero reservar **sem criar conta**, informando apenas nome completo e telefone, para agendar rapidamente.
**História 6** – Como **cliente**, quero consultar as quadras e horários livres e confirmar uma reserva, para garantir meu horário sem conflito com outros atletas.
**História 7** – Como **proprietário**, quero gerar relatórios das locações de um período identificando os clientes, para acompanhar o uso e o faturamento do espaço.
**História 8** – Como **proprietário**, quero cadastrar quadras e disponibilizá-las (ou não) para agendamento, para controlar o que os clientes podem reservar.

### 4.2 Cenários de teste (BDD)

**Principal 1** – *Dado que* existem reservas ativas feitas neste navegador, *quando* o cliente abre "Minhas reservas", *então* elas são exibidas com a opção de cancelar.
**Alternativo 1** – *Dado que* não existem reservas ativas, *quando* o cliente abre "Minhas reservas", *então* é exibida a mensagem "Nenhuma reserva ativa".

**Principal 2** – *Dado que* existe uma quadra sem reservas futuras, *quando* o proprietário clica em "Excluir" e confirma, *então* a quadra é removida e o sistema informa "Quadra excluída com sucesso".
**Alternativo 2a** – *Dado que* existe uma quadra, *quando* o proprietário clica em "Excluir" e cancela, *então* nada é alterado.
**Alternativo 2b** – *Dado que* a quadra possui reservas futuras, *quando* o proprietário tenta excluí-la, *então* o sistema bloqueia e sugere desativá-la.

**Principal 3** – *Dado que* estou na tela de login do proprietário, *quando* informo e-mail e senha corretos, *então* acesso o painel de gestão.
**Alternativo 3a** – *Dado que* estou na tela de login, *quando* informo e-mail e/ou senha errados, *então* aparece "E-mail ou senha incorretos".
**Alternativo 3b** – *Dado que* estou logado, *quando* tento salvar uma quadra sem os campos obrigatórios, *então* aparece "Preencha todos os campos obrigatórios".

**Principal 4** – *Dado que* existem reservas no dia selecionado, *quando* o proprietário abre "Agendamentos", *então* todas as reservas ativas do dia são listadas com nome e telefone do cliente.
**Alternativo 4** – *Dado que* não existem reservas no dia, *então* é exibida "Nenhuma reserva ativa".

**Principal 5** – *Dado que* o cliente não tem conta, *quando* escolhe um horário livre, *então* o sistema pede apenas nome completo e telefone.
**Alternativo 5** – *Dado que* o cliente já tem 2 reservas ativas na data com o mesmo telefone, *quando* tenta a terceira, *então* o sistema recusa com "Limite de 2 horários por dia atingido para este telefone".

**Principal 6** – *Dado que* o cliente está na tela de horários da quadra, *quando* seleciona uma data e um horário livre e clica em "Confirmar Reserva", *então* a reserva é registrada, a confirmação é exibida e o horário passa a "Ocupado".
**Alternativo 6** – *Dado que* dois clientes tentam reservar a mesma quadra e horário simultaneamente, *quando* o segundo confirma após o primeiro, *então* o sistema não permite a duplicidade e exibe "Este horário acabou de ser reservado por outro atleta".

**Principal 7** – *Dado que* existem locações no período, *quando* o proprietário escolhe o período (e opcionalmente a quadra), *então* o sistema mostra total de locações, receita estimada, a lista de clientes com quantidade e valor, e o detalhamento das locações, com opção de exportar CSV.
**Alternativo 7** – *Dado que* não existem locações no período, *então* é exibida "Nenhuma locação no período selecionado".

## 5. Requisitos não funcionais (resumo)

| ID | Categoria | Requisito |
|----|-----------|-----------|
| RNF01 | Usabilidade | Interface em português; o cliente conclui uma reserva em menos de 3 minutos |
| RNF02 | Segurança | Controle de acesso por papel (PROPRIETÁRIO e CLIENTE) via Firestore Security Rules |
| RNF03 | Portabilidade | Funciona nas versões atuais de Chrome, Edge, Firefox e Safari, em desktop e celular (layout responsivo) |
| RNF04 | Desempenho | Grade de horários e confirmação em menos de 3 s em conexão estável |
| RNF05 | Manutenibilidade | Arquitetura Controller-Service-Repository, separando telas, regras e dados |
| RNF06 | Robustez/Fuso | Horários no fuso de Brasília (UTC−03:00); registros de criação em UTC |
| RNF07 | Confiabilidade | Disponibilidade mínima de 99% no horário de funcionamento (06:00–23:00), apoiada na infraestrutura do Firebase |
| RNF08 | Privacidade (LGPD) | Nome e telefone visíveis apenas ao proprietário e ao próprio cliente; uso exclusivo para contato sobre a reserva |

O detalhamento, a rastreabilidade e os critérios de aceitação estão no **Documento de Requisitos** (`02-documento-requisitos.md`).

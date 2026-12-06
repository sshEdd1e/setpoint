# Estrutura Analítica do Projeto (EAP) – SetPoint

**Versão:** 1.0 · **Data:** 04/12/2026
**Base:** Documento de Requisitos v1.0, Gerenciamento dos Custos e Gerenciamento do Tempo (pacotes 1.1 a 1.6)

A EAP decompõe todo o trabalho do projeto em entregas e pacotes de trabalho. Os seis pacotes de primeiro nível são os mesmos usados nos documentos de custos e de tempo, e as horas batem com a tabela de recursos humanos (400 h). A regra dos 100% vale: nada fora da EAP faz parte do escopo, e cada hora estimada pertence a um único pacote.

## 1. Estrutura (decomposição)

```
1 SetPoint – Sistema web de agendamento de quadras de tênis ............ 400 h
├── 1.1 Gerenciamento do projeto ...................................... 30 h
│   ├── 1.1.1 Iniciação e definição do escopo do MVP .................... 6 h
│   ├── 1.1.2 Documento de visão e documento de requisitos .............. 8 h
│   ├── 1.1.3 Planos de gerenciamento (tempo, custos, riscos, qualidade) 10 h
│   └── 1.1.4 Monitoramento e controle (reuniões e acompanhamento) ...... 6 h
├── 1.2 Design UI/UX .................................................. 50 h
│   ├── 1.2.1 Fluxos de navegação e wireframes ......................... 16 h
│   ├── 1.2.2 Protótipo das telas do cliente (Figma) ................... 18 h
│   └── 1.2.3 Protótipo das telas do proprietário (Figma) .............. 16 h
├── 1.3 Desenvolvimento Flutter Web .................................. 150 h
│   ├── 1.3.1 Estrutura do app (arquitetura, tema, rotas) .............. 10 h
│   ├── 1.3.2 Consulta de quadras/horários e agendamento ............... 50 h
│   ├── 1.3.3 Minhas reservas (consulta e cancelamento) ................ 14 h
│   ├── 1.3.4 Login do proprietário e gestão de quadras ................ 34 h
│   └── 1.3.5 Agendamentos e relatórios do proprietário ................ 42 h
├── 1.4 Backend e Firebase ........................................... 100 h
│   ├── 1.4.1 Modelagem dos dados (Firestore) .......................... 12 h
│   ├── 1.4.2 Configuração do Firebase e autenticação .................. 16 h
│   ├── 1.4.3 Regras de segurança (Security Rules) ..................... 20 h
│   ├── 1.4.4 Regras de agendamento e concorrência (transações) ........ 36 h
│   └── 1.4.5 Repositórios (modo Firebase e modo demonstração) ......... 16 h
├── 1.5 Testes e validação ............................................ 60 h
│   ├── 1.5.1 Plano de testes e critérios de aceitação .................. 8 h
│   ├── 1.5.2 Testes automatizados (unitários e de widget) ............. 20 h
│   ├── 1.5.3 Testes funcionais (BDD) e de segurança ................... 18 h
│   └── 1.5.4 Teste de usabilidade e correções ......................... 14 h
└── 1.6 Entrega ....................................................... 10 h
    ├── 1.6.1 Build e publicação da versão web .......................... 4 h
    └── 1.6.2 Documento final (PDF) e apresentação ...................... 6 h
```

## 2. Resumo por pacote (alinhado a custos e tempo)

| Código | Pacote | Horas | Valor/hora | Custo (R$) | Responsável principal |
|--------|--------|------:|-----------:|-----------:|-----------------------|
| 1.1 | Gerenciamento do projeto | 30 | 40,00 | 1.200,00 | Edson |
| 1.2 | Design UI/UX | 50 | 30,00 | 1.500,00 | Iasmin |
| 1.3 | Desenvolvimento Flutter Web | 150 | 35,00 | 5.250,00 | Edson |
| 1.4 | Backend e Firebase | 100 | 40,00 | 4.000,00 | Erick |
| 1.5 | Testes e validação | 60 | 25,00 | 1.500,00 | Vitor |
| 1.6 | Entrega | 10 | 40,00 | 400,00 | Edson |
| | **Total** | **400** | | **13.850,00** | |

> Nos documentos de custos e de tempo, 1.1 e 1.6 aparecem somados (40 h, R$ 1.600,00). Aqui foram separados: 30 h de gerenciamento e 10 h de entrega.

## 3. Dicionário da EAP

| Código | Pacote de trabalho | Descrição / entregável | Critério de aceitação | Atividades |
|--------|--------------------|------------------------|-----------------------|------------|
| 1.1.1 | Iniciação e escopo | Definição do MVP, premissas e restrições | Escopo do MVP aprovado pelo grupo | A01 |
| 1.1.2 | Visão e requisitos | Documento de Visão e Documento de Requisitos | Requisitos rastreáveis às histórias e à EAP | A02 |
| 1.1.3 | Planos de gerenciamento | Planos de tempo, custos, riscos e qualidade + planilha de custos | Documentos coerentes entre si (mesmas horas e valores) | A03 |
| 1.1.4 | Monitoramento e controle | Reuniões semanais de 30 min, controle de horas no Trello e na planilha | Atas/registros semanais; desvios > 10% tratados | A04 |
| 1.2.1 | Fluxos e wireframes | Fluxos do cliente e do proprietário, wireframes de baixa fidelidade | Fluxo de reserva em até 3 passos | A05 |
| 1.2.2 | Protótipo do cliente | Telas: quadras, horários, formulário, confirmação, minhas reservas | Validado pelo grupo | A06 |
| 1.2.3 | Protótipo do proprietário | Telas: login, quadras, agendamentos, relatórios | Validado pelo grupo | A07 |
| 1.3.1 | Estrutura do app | Projeto Flutter Web, tema, rotas, injeção de dependências | App executa no navegador | A13 |
| 1.3.2 | Consulta e agendamento | Listagem de quadras, grade de horários, formulário nome/telefone, confirmação | RF01–RF05 aprovados | A14, A15 |
| 1.3.3 | Minhas reservas | Lista das reservas do navegador e cancelamento | RF06 aprovado | A16 |
| 1.3.4 | Login e gestão de quadras | Login do proprietário, CRUD e disponibilização de quadras | RF07–RF11, RF15 aprovados | A17, A18 |
| 1.3.5 | Agendamentos e relatórios | Consulta diária de agendamentos, relatório por período com clientes, CSV | RF12–RF14 aprovados | A19, A20 |
| 1.4.1 | Modelagem dos dados | Coleções `courts`, `bookings`, `slots`, `dailyLimits`, `owners` | Modelo revisado e documentado | A08 |
| 1.4.2 | Firebase e autenticação | Projeto Firebase, login e-mail/senha e anônimo | Login do proprietário funcionando | A09 |
| 1.4.3 | Regras de segurança | `firestore.rules` por papel | Testes de autorização aprovados (RNF02, RNF08) | A10 |
| 1.4.4 | Regras de agendamento | Transação: trava do horário + limite diário + reserva | Sem duplicidade em teste concorrente (RNF09) | A11 |
| 1.4.5 | Repositórios | Contratos + implementação Firebase e local (demonstração) | App funciona nos dois modos | A12 |
| 1.5.1 | Plano de testes | Casos de teste a partir dos cenários BDD | Todos os RF com caso de teste | A21 |
| 1.5.2 | Testes automatizados | `flutter test` (regras, serviço, relatório, widgets) + CI | 100% dos testes passando | A22 |
| 1.5.3 | Testes funcionais e de segurança | Execução dos cenários BDD e testes das regras de acesso | Nenhum defeito crítico aberto | A23 |
| 1.5.4 | Usabilidade e correções | Sessão com ≥ 5 usuários, questionário SUS, correções | SUS ≥ 70; reserva < 3 min | A24 |
| 1.6.1 | Publicação web | `flutter build web` + Firebase Hosting | URL pública acessível | A25 |
| 1.6.2 | Documento final e apresentação | PDF com artefatos, introdução, conclusão e link do GitHub; slides/demonstração | Entregue no Moodle até 06/12/2026 | A26 |

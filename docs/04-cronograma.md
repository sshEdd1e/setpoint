# Cronograma – SetPoint

**Versão:** 1.0 · **Data:** 04/12/2026
**Base:** EAP v1.0 e documento "Gerenciamento do Tempo do Projeto" (30/10/2026)

## 1. Premissas

- Janela do projeto: **12/10/2026 a 04/12/2026** (8 semanas, S1–S8); reserva de tempo em **05 e 06/12** (≈ 40 h).
- Capacidade: 5 integrantes × **10 h/semana em média** = 50 h por semana em média, **400 h** no total (**80 h por pessoa**). A carga de cada integrante varia de semana para semana conforme as atividades atribuídas; picos são compensados em semanas de menor carga (por exemplo, semanas de prova), mantendo o total de 80 h por pessoa.
- Feriados: 12/10, 02/11 e 20/11. Provas: 27/10 e 04/12. Entregas da disciplina: 30/10.
- Entrega do trabalho: **06/12/2026** (Moodle). Apresentações: **11/12 e 15/12/2026**.
- Ferramentas: Trello (tarefas), GanttProject (Gantt), planilha de horas, GitHub (código).

| Semana | Período |
|--------|---------|
| S1 | 12/10 – 18/10 |
| S2 | 19/10 – 25/10 |
| S3 | 26/10 – 01/11 |
| S4 | 02/11 – 08/11 |
| S5 | 09/11 – 15/11 |
| S6 | 16/11 – 22/11 |
| S7 | 23/11 – 29/11 |
| S8 | 30/11 – 04/12 |

## 2. Papéis da equipe

| Integrante | Papel principal | Papéis secundários |
|------------|-----------------|--------------------|
| Edson Paschoal Neto | Gerente de projeto e desenvolvedor Flutter (telas do cliente) | Documentação final |
| Iasmin Lessa Ghirlinzone | Designer UI/UX e desenvolvedora Flutter (telas do proprietário) | Plano de riscos |
| Gabriel Soares Avelino | Desenvolvedor Flutter (dados e relatórios) | Requisitos |
| Vitor Gomes Ferreira | Analista de qualidade e testes | Regras de negócio |
| Erick Yuri Coura Paiva Rodrigues | Desenvolvedor backend (Firebase) e DevOps | Custos |

## 3. Atividades, dependências, durações e responsáveis

Dependências do tipo término-início (TI), salvo indicação. As relações início-início e término-término indicam **paralelismo planejado** (*fast tracking*): a atividade sucessora começa com parte da predecessora pronta, o que encurta o prazo em troca de algum risco de retrabalho (coberto pelo risco R05 e pela reserva de 40 h).

| ID | Atividade | EAP | Horas | Início | Fim | Predecessoras | Responsáveis (horas) |
|----|-----------|-----|------:|--------|-----|---------------|----------------------|
| A01 | Iniciação e definição do escopo do MVP | 1.1.1 | 6 | 13/10 | 14/10 | — | Edson (6) |
| A02 | Documento de visão e de requisitos | 1.1.2 | 8 | 14/10 | 18/10 | A01 | Gabriel (4), Vitor (4) |
| A03 | Planos de gerenciamento (tempo, custos, riscos) | 1.1.3 | 10 | 19/10 | 30/10 | A02 | Edson (4), Erick (3), Iasmin (3) |
| A04 | Monitoramento e controle semanal | 1.1.4 | 6 | 13/10 | 04/12 | — | Edson (2), Iasmin (1), Gabriel (1), Vitor (1), Erick (1) |
| A05 | Fluxos de navegação e wireframes | 1.2.1 | 16 | 14/10 | 18/10 | A01 | Iasmin (16) |
| A06 | Protótipo das telas do cliente | 1.2.2 | 18 | 19/10 | 01/11 | A05 | Iasmin (10), Edson (8) |
| A07 | Protótipo das telas do proprietário | 1.2.3 | 16 | 19/10 | 01/11 | A05 | Iasmin (8), Gabriel (8) |
| A08 | Modelagem dos dados (Firestore) | 1.4.1 | 12 | 14/10 | 18/10 | A01 | Erick (8), Gabriel (4) |
| A09 | Configuração do Firebase e autenticação | 1.4.2 | 16 | 19/10 | 25/10 | A08 | Erick (16) |
| A10 | Regras de segurança (Security Rules) | 1.4.3 | 20 | 26/10 | 01/11 | A09 | Erick (20) |
| A11 | Regras de agendamento e concorrência | 1.4.4 | 36 | 03/11 | 15/11 | A08, A10 | Erick (20), Vitor (16) |
| A12 | Repositórios Firebase e modo demonstração | 1.4.5 | 16 | 10/11 | 19/11 | A11 (início-início + 1 semana) | Gabriel (16) |
| A13 | Estrutura do app Flutter Web | 1.3.1 | 10 | 15/10 | 25/10 | A01 | Edson (10) |
| A14 | Consulta de quadras e horários | 1.3.2 | 30 | 26/10 | 08/11 | A13; A06 (início-início + 1 semana) | Edson (30) |
| A15 | Formulário de agendamento e confirmação | 1.3.2 | 20 | 09/11 | 15/11 | A14, A11 (término-término) | Iasmin (8), Vitor (7), Gabriel (5) |
| A16 | Minhas reservas (consulta e cancelamento) | 1.3.3 | 14 | 16/11 | 22/11 | A15 | Edson (14) |
| A17 | Login do proprietário | 1.3.4 | 10 | 03/11 | 08/11 | A07, A09, A13 | Iasmin (10) |
| A18 | Gestão de quadras (CRUD e disponibilização) | 1.3.4 | 24 | 09/11 | 22/11 | A17 | Iasmin (24) |
| A19 | Consulta de agendamentos do proprietário | 1.3.5 | 18 | 16/11 | 27/11 | A15, A17 | Gabriel (18) |
| A20 | Relatórios de locações | 1.3.5 | 24 | 23/11 | 01/12 | A19 (início-início + 1 semana) | Gabriel (24) |
| A21 | Plano de testes e critérios de aceitação | 1.5.1 | 8 | 09/11 | 15/11 | A02 | Vitor (8) |
| A22 | Testes automatizados (unitários, widget, CI) | 1.5.2 | 20 | 16/11 | 29/11 | A11, A15, A21 | Vitor (20) |
| A23 | Testes funcionais (BDD) e de segurança | 1.5.3 | 18 | 25/11 | 02/12 | A10, A18; A19 (término-término) | Vitor (10), Erick (8) |
| A24 | Teste de usabilidade e correções | 1.5.4 | 14 | 30/11 | 03/12 | A20, A23 (término-término) | Vitor (14) |
| A25 | Build e publicação da versão web | 1.6.1 | 4 | 03/12 | 03/12 | A24 | Erick (4) |
| A26 | Documento final (PDF) e apresentação | 1.6.2 | 6 | 03/12 | 06/12 | A25 | Edson (6) |
| | **Total** | | **400** | | | | |

### Carga por integrante

| Integrante | Atividades | Horas |
|------------|------------|------:|
| Edson | A01, A03, A04, A06, A13, A14, A16, A26 | 80 |
| Iasmin | A03, A04, A05, A06, A07, A15, A17, A18 | 80 |
| Gabriel | A02, A04, A07, A08, A12, A15, A19, A20 | 80 |
| Vitor | A02, A04, A11, A15, A21, A22, A23, A24 | 80 |
| Erick | A03, A04, A08, A09, A10, A11, A23, A25 | 80 |
| **Total** | | **400** |

## 4. Marcos

| Marco | Data | Critério |
|-------|------|----------|
| M1 – Escopo do MVP aprovado | 14/10 | A01 concluída |
| M2 – Documentos de tempo, custos e riscos entregues | 30/10 | A03 concluída |
| M3 – Protótipo pronto | 01/11 | A06 e A07 concluídas |
| M4 – Backend pronto | 19/11 | A11 e A12 concluídas |
| M5 – Telas do cliente e gestão de quadras prontas | 22/11 | A16 e A18 concluídas |
| M6 – Funcionalidades completas | 01/12 | A20 concluída |
| M7 – Versão de demonstração publicada | 03/12 | A25 concluída |
| M8 – Entrega do trabalho no Moodle | 06/12 | A26 concluída |
| M9 – Apresentações | 11/12 e 15/12 | protótipo funcional apresentado |

## 5. Gráfico de Gantt

```mermaid
gantt
    title SetPoint – Cronograma (2026)
    dateFormat  YYYY-MM-DD
    axisFormat  %d/%m
    excludes    2026-10-12, 2026-11-02, 2026-11-20

    section 1.1 Gerenciamento
    A01 Escopo do MVP            :a01, 2026-10-13, 2026-10-14
    A02 Visão e requisitos       :a02, 2026-10-14, 2026-10-18
    A03 Planos de gerenciamento  :a03, 2026-10-19, 2026-10-30
    A04 Monitoramento e controle :a04, 2026-10-13, 2026-12-04

    section 1.2 Design UI/UX
    A05 Fluxos e wireframes      :crit, a05, 2026-10-14, 2026-10-18
    A06 Protótipo cliente        :crit, a06, 2026-10-19, 2026-11-01
    A07 Protótipo proprietário   :a07, 2026-10-19, 2026-11-01

    section 1.4 Backend
    A08 Modelagem dos dados      :a08, 2026-10-14, 2026-10-18
    A09 Firebase e autenticação  :a09, 2026-10-19, 2026-10-25
    A10 Regras de segurança      :a10, 2026-10-26, 2026-11-01
    A11 Regras de agendamento    :a11, 2026-11-03, 2026-11-15
    A12 Repositórios             :a12, 2026-11-10, 2026-11-19

    section 1.3 Flutter Web
    A13 Estrutura do app         :a13, 2026-10-15, 2026-10-25
    A14 Quadras e horários       :crit, a14, 2026-10-26, 2026-11-08
    A15 Agendamento              :crit, a15, 2026-11-09, 2026-11-15
    A16 Minhas reservas          :a16, 2026-11-16, 2026-11-22
    A17 Login proprietário       :a17, 2026-11-03, 2026-11-08
    A18 Gestão de quadras        :a18, 2026-11-09, 2026-11-22
    A19 Agendamentos (prop.)     :crit, a19, 2026-11-16, 2026-11-27
    A20 Relatórios               :crit, a20, 2026-11-23, 2026-12-01

    section 1.5 Testes
    A21 Plano de testes          :a21, 2026-11-09, 2026-11-15
    A22 Testes automatizados     :a22, 2026-11-16, 2026-11-29
    A23 Testes funcionais/seg.   :crit, a23, 2026-11-25, 2026-12-02
    A24 Usabilidade e correções  :crit, a24, 2026-11-30, 2026-12-03

    section 1.6 Entrega
    A25 Publicação web           :crit, a25, 2026-12-03, 2026-12-03
    A26 Documento final          :crit, a26, 2026-12-03, 2026-12-06
    Entrega no Moodle            :milestone, m8, 2026-12-06, 0d
```

![Cronograma no Jira](image.png)

## 6. Caminho crítico

**A01 → A05 → A06 → A14 → A15 → A19 → A20 → A24 → A25 → A26**

É a sequência sem folga: planejamento → fluxos → protótipo do cliente → telas de consulta e agendamento → telas do proprietário (agendamentos e relatórios) → testes de usabilidade e correções → publicação → entrega. Atraso em qualquer uma delas atrasa a entrega.

Atividades com folga (podem andar em paralelo ao caminho crítico): modelagem e configuração do Firebase (A08–A10), login do proprietário (A17), plano de testes (A21) e repositórios (A12).

**Respostas a atrasos no caminho crítico** (na ordem): (1) usar a reserva de ≈ 40 h de 05–06/12; (2) adiar funcionalidades secundárias (avaliações — **já acionado**; exportação CSV); (3) simplificar as telas do proprietário. Como a equipe já trabalha no limite de 10 h/pessoa/semana, não é possível "colocar mais gente" (*crashing*); o prazo é protegido cortando escopo.

## 7. Controle do cronograma

- Reunião semanal de 30 min (A04): o que foi feito, o que falta, impedimentos.
- Cada integrante registra horas por atividade no Trello e na planilha.
- Gatilhos de ação: atividade com estouro > 10% das horas ou caminho crítico atrasado ≥ 2 dias úteis.
- Mudanças de escopo passam por **solicitação de mudança** (escopo, prazo, custo) registrada e aprovada pelo grupo — exemplo: migração de app móvel para **web** e cliente **sem login** (ver Plano de Riscos, R10).

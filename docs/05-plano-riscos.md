# Plano de Gerenciamento dos Riscos – SetPoint

**Versão:** 1.1 · **Data:** 04/12/2026
**Base:** "Gerenciamento dos Riscos do Projeto" v1.0 (30/10/2026), atualizado com o escopo web, a EAP, o cronograma e o orçamento.

## 1. Objetivo

Identificar, analisar e planejar respostas aos eventos incertos que podem afetar escopo, cronograma, custos e qualidade do SetPoint, e definir como os riscos serão monitorados até a entrega (06/12/2026).

## 2. Metodologia

- **Identificação:** brainstorming da equipe, revisão das premissas (Visão §3.2) e lições de projetos anteriores.
- **Análise qualitativa:** probabilidade (P) e impacto (I) em três níveis — Baixo (1), Médio (2), Alto (3).
- **Grau = P × I:** Muito baixo (1) · Baixo (2) · Médio (3–4) · Alto (6) · Muito alto (9).
- **Prioridade:** riscos Alto e Muito alto recebem resposta planejada e acompanhamento semanal.
- **Estratégias (PMBOK):** prevenir, mitigar, transferir, aceitar (ameaças).
- **Reservas:** reserva de contingência de **R$ 1.413,00** (10% do subtotal de custos) ≈ **40 h** de trabalho, usada no fim de semana de 05–06/12 e em horas extras pontuais registradas.

### Matriz de probabilidade × impacto

| P \ I | Baixo (1) | Médio (2) | Alto (3) |
|-------|-----------|-----------|----------|
| **Alta (3)** | 3 | 6 | 9 — R05 |
| **Média (2)** | 2 — R06 | 4 — R07, R11 | 6 — R02, R03, R09 |
| **Baixa (1)** | 1 — R08 | 2 — R12 | 3 — R01, R04 |

R10 já ocorreu e é tratado como questão (*issue*) — ver §5.

## 3. Registro de riscos

| ID | Risco (causa → evento → efeito) | Categoria | P | I | Grau | Responsável | Gatilho |
|----|----------------------------------|-----------|---|---|------|-------------|---------|
| R01 | Concorrência de acessos → duas reservas para a mesma quadra/horário → conflito no local | Técnico | 1 | 3 | 3 Médio | Erick | Teste concorrente com duplicidade |
| R02 | Regras do Firebase mal configuradas → acesso indevido a dados ou funções → vazamento/alteração indevida | Técnico/Segurança | 2 | 3 | 6 Alto | Erick | Teste de autorização falhando |
| R03 | Pouca experiência com Flutter/Firebase → dificuldade de integração → atraso nas funcionalidades | Técnico | 2 | 3 | 6 Alto | Gabriel | Integração não funcional ao fim da S3 |
| R04 | Requisitos incompletos → mudanças de escopo durante o desenvolvimento → retrabalho | Escopo | 1 | 3 | 3 Médio | Edson | Solicitação de mudança aberta |
| R05 | Estimativas otimistas e provas/entregas paralelas → atrasos nas funcionalidades → prazo de 8 semanas comprometido | Cronograma | 3 | 3 | 9 Muito alto | Edson | Caminho crítico atrasado ≥ 2 dias úteis ou atividade > 10% das horas |
| R06 | Compromissos acadêmicos/pessoais → indisponibilidade de integrantes → tarefas paradas | Equipe | 2 | 1 | 2 Baixo | Edson | Integrante sem registrar horas na semana |
| R07 | Comunicação falha com o professor/avaliador → expectativas divergentes → retrabalho nos artefatos | Externo | 2 | 2 | 4 Médio | Edson | Dúvida não esclarecida após aula |
| R08 | Instabilidade ou limites do plano gratuito do Firebase/GitHub → serviço indisponível → testes e demonstração bloqueados | Ferramentas | 1 | 1 | 1 Muito baixo | Erick | Erro de cota ou indisponibilidade |
| R09 | Tempo de testes comprimido no fim → defeitos relevantes na versão final → demonstração com falhas | Técnico/Qualidade | 2 | 3 | 6 Alto | Vitor | Testes automatizados < 100% passando na S7 |
| R10 | Divergência entre o planejado (app móvel, cliente com cadastro) e o enunciado (web, cliente sem login) → refazer escopo | Escopo | — | 3 | **Ocorreu** | Edson | Identificado na revisão do enunciado |
| R11 | Coleta de nome e telefone sem login → exposição de dados pessoais (LGPD) → dano a clientes e à imagem | Legal/Segurança | 2 | 2 | 4 Médio | Erick | Dado pessoal acessível sem autorização |
| R12 | Reserva sem login → reservas falsas ou não comparecimento → quadras bloqueadas sem uso | Negócio | 1 | 2 | 2 Baixo | Iasmin | Reclamação do proprietário / reservas sem comparecimento |

## 4. Plano de resposta

| ID | Estratégia | Ação preventiva / mitigação | Ação de contingência |
|----|------------|-----------------------------|----------------------|
| R01 | Prevenir | Documento-trava `slots/{quadra_data_hora}` criado em **transação** do Firestore junto com a reserva; teste automatizado de duplicidade e teste manual com dois navegadores | Suspender reservas no horário afetado, cancelar a duplicada e avisar o cliente pelo telefone |
| R02 | Mitigar | `firestore.rules` por papel (owners/cliente); revisão em par; testes de autorização antes da entrega (A23) | Restringir imediatamente o acesso (regras "negar tudo"), corrigir e verificar acessos indevidos |
| R03 | Mitigar | Prova de conceito da integração no início (A08–A10, com folga); **modo demonstração** local para não depender do Firebase | Redistribuir esforço para a integração; apresentar em modo demonstração se necessário |
| R04 | Prevenir | Escopo do MVP fechado em A01; histórias e BDD validados; fora do escopo explícito no Documento de Requisitos | Solicitação de mudança (escopo, prazo, custo); adiar itens não essenciais |
| R05 | Mitigar | Marcos intermediários (M1–M9); acompanhamento semanal de horas; reserva de 40 h | Usar a reserva; **adiar avaliações (acionado)** e CSV; simplificar telas do proprietário |
| R06 | Aceitar (ativo) | Distribuir tarefas pela disponibilidade; código em GitHub e documentação atualizada para qualquer um assumir | Reatribuir tarefas e reajustar o cronograma |
| R07 | Mitigar | Tirar dúvidas em aula, registrar decisões e premissas nos documentos | Reunião extra com o professor; formalizar decisão |
| R08 | Aceitar (ativo) | Monitorar cotas; manter código versionado; modo demonstração | Usar o modo demonstração e retomar a integração depois |
| R09 | Mitigar | Plano de testes desde a S5; testes automatizados e CI a cada push; critérios de aceitação por requisito | Priorizar defeitos críticos; realocar horas para testes; adiar secundárias |
| R11 | Prevenir | Disponibilidade lida de `slots` (sem dados pessoais); `bookings` só para proprietário e o próprio cliente; finalidade informada no formulário | Revogar acesso, corrigir regras, avaliar comunicação aos afetados |
| R12 | Aceitar | Limite de 2 horários/dia por telefone; proprietário pode cancelar reservas; telefone obrigatório para contato | Proprietário cancela e libera o horário; evolução futura: confirmação por SMS |

## 5. Questões (riscos que ocorreram)

| ID | O que ocorreu | Resposta adotada | Efeito em escopo, prazo e custo |
|----|---------------------------------|------------------|----------------------------------|
| R10 | Visão v1.0 previa app móvel e cadastro do cliente; o enunciado exige **web** e cliente **sem login** | Solicitação de mudança aprovada pelo grupo: Visão v1.1, requisitos revisados, login anônimo transparente no Firebase | Flutter Web reduz o esforço de testes em dispositivos; horas e custos mantidos (400 h / R$ 15.543,00) |
| R05 | Atraso previsto pelo acúmulo de provas e entregas | Avaliações de usuários adiadas (≈ 20 h liberadas) | Escopo reduzido sem afetar requisitos do enunciado |
| — | Cloud Functions exigiriam o plano pago (Blaze) | Regras de concorrência em transações + Security Rules | Mantido o orçamento de infraestrutura |

## 6. Monitoramento e controle

- Revisão do registro de riscos na reunião semanal (A04), com atualização de P, I e status.
- Riscos novos são incluídos com responsável e gatilho.
- Uso da reserva de contingência é registrado (horas, motivo e risco associado) na planilha de custos.
- Indicadores observados: horas planejadas × realizadas, testes passando no CI, defeitos críticos abertos.

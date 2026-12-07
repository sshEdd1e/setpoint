# Plano de Gerenciamento da Qualidade – SetPoint

**Versão:** 1.0 · **Data:** 04/12/2026
**Base:** Documento de Requisitos v1.0, EAP (pacote 1.5 – 60 h), Cronograma (A21–A24) e Plano de Riscos (R01, R02, R09, R11)

## 1. Objetivo e política de qualidade

Garantir que o SetPoint atenda aos requisitos do enunciado e às necessidades dos clientes e do proprietário, com foco em: **reservas corretas (sem conflito), segurança dos dados pessoais e facilidade de uso**. A qualidade é planejada (este plano), garantida (processos durante o desenvolvimento) e controlada (medições e testes sobre as entregas), conforme o PMBOK.

Princípio adotado: **prevenção é mais barata que inspeção**. Por isso as regras de negócio foram isoladas e testadas automaticamente desde o início, e o CI roda os testes a cada alteração.

## 2. Padrões e referências

- **ISO/IEC 25010** – características de qualidade do produto (adequação funcional, usabilidade, segurança, confiabilidade, eficiência, manutenibilidade, portabilidade).
- **Dart/Flutter lints** (`flutter_lints`) e `flutter analyze`.
- **LGPD** – tratamento de nome e telefone dos clientes.
- Cenários **BDD** (Dado/Quando/Então) do Documento de Visão como critérios de aceitação.

## 3. Papéis

| Papel | Responsável | Atribuições |
|-------|-------------|-------------|
| Responsável pela qualidade | Vitor | Plano de testes, testes automatizados, consolidação das métricas |
| Revisor de segurança | Erick | Revisão das `firestore.rules` e testes de autorização |
| Revisores de código | Todos (em par) | Revisão antes de integrar código à branch principal |
| Gerente do projeto | Edson | Acompanhar métricas na reunião semanal e decidir ações corretivas |

## 4. Métricas e critérios de aceitação

| ID | Métrica | Característica | Meta | Como medir | Quando |
|----|---------|----------------|------|------------|--------|
| M1 | Testes automatizados passando | Adequação funcional | 100% | `flutter test` no CI | A cada push |
| M2 | Erros na análise estática | Manutenibilidade | 0 erros (avisos analisados) | `flutter analyze` no CI | A cada push |
| M3 | Build web | Portabilidade | Sucesso | `flutter build web` no CI | A cada push |
| M4 | Cobertura das regras de negócio | Adequação funcional | RN01–RN09 com ao menos 1 teste | Matriz de rastreabilidade (Requisitos §6) | S7 |
| M5 | Cenários BDD aprovados | Adequação funcional | 100% dos cenários principais; ≥ 90% dos alternativos | Execução manual (A23) | S8 |
| M6 | Defeitos críticos abertos na entrega | Confiabilidade | 0 | Registro de defeitos (Issues do GitHub) | 03/12 |
| M7 | Duplicidade de reservas em teste concorrente | Integridade | 0 ocorrências | 2 navegadores reservando o mesmo horário (≥ 10 tentativas) | S8 |
| M8 | Testes de autorização | Segurança | 100% aprovados | Acesso a `bookings`/`courts` sem permissão deve ser negado | S8 |
| M9 | Tempo para concluir uma reserva | Usabilidade | < 3 min (média) | Teste com ≥ 5 usuários | S8 |
| M10 | Satisfação (SUS) | Usabilidade | ≥ 70 | Questionário SUS após o teste | S8 |
| M11 | Tempo de resposta da grade de horários | Eficiência | < 3 s | DevTools do navegador | S8 |
| M12 | Compatibilidade de navegadores | Portabilidade | Chrome, Edge, Firefox e Safari sem falhas bloqueantes | Checklist | S8 |
| M13 | Desvio de horas por atividade | Processo | ≤ 10% | Planilha de horas (planejado × realizado) | Semanal |

**Classificação de defeitos:** *crítico* (impede reserva, permite duplicidade ou expõe dados), *alto* (função não funciona, mas há contorno), *médio* (erro de apresentação/validação), *baixo* (cosmético). Defeitos críticos bloqueiam a entrega.

## 5. Garantia da qualidade (processo)

1. **Requisitos verificáveis:** todo RF tem critério de aceitação e cenário BDD.
2. **Arquitetura testável:** regras em `BookingRules`/`BookingService`, independentes de tela e banco (RNF05).
3. **Controle de versão:** GitHub; commits pequenos e descritivos; cada integrante com seu usuário.
4. **Revisão em par:** código revisado por outro integrante antes de ir para a `main`.
5. **Integração contínua:** GitHub Actions executa M1–M3 em todo push e pull request.
6. **Definição de pronto (DoD):** código revisado + testes passando + critério de aceitação atendido + documentação atualizada.
7. **Auditoria de coerência dos documentos:** horas e valores conferidos entre EAP, cronograma e planilha de custos a cada versão.

## 6. Controle da qualidade (verificações)

| Tipo de teste | Escopo | Ferramenta / artefato | Atividade |
|---------------|--------|-----------------------|-----------|
| Unitário | Regras de horários, limites, validações, formatação | `test/booking_rules_test.dart` | A22 |
| Integração de serviço | Agendar, duplicidade, limite diário, cancelar, quadras | `test/booking_service_test.dart` | A22 |
| Relatórios | Totais, filtro por quadra, cancelados, CSV | `test/report_service_test.dart` | A22 |
| Widget | Tela inicial, reserva sem login, login inválido | `test/widget_test.dart` | A22 |
| Funcional (BDD) | Cenários P1–P7 e alternativos | Roteiro manual | A23 |
| Segurança | Regras do Firestore por papel | Console/emulador do Firebase | A23 |
| Concorrência | Mesma quadra/horário em dois navegadores | Roteiro manual | A23 |
| Usabilidade | Fluxo de reserva e painel do proprietário | Sessões + SUS | A24 |

## 7. Custo da qualidade

| Tipo | Itens | Horas | Custo estimado |
|------|-------|------:|---------------:|
| Prevenção | Plano de testes (A21), revisão em par, CI | 8 h + revisões | R$ 200,00 + revisões |
| Avaliação | Testes automatizados, funcionais e de segurança (A22, A23) | 38 h | R$ 950,00 |
| Falhas internas | Correções após testes e usabilidade (A24) | 14 h | R$ 350,00 |
| Materiais | Sessões de usabilidade | — | R$ 120,00 |
| **Total** | Pacote 1.5 + outros custos diretos | **60 h** | **R$ 1.620,00** |

Os valores seguem a planilha de custos (testes a R$ 25,00/h; provisão de R$ 120,00 para testes de usabilidade).

## 8. Resultados medidos até a entrega (06/12/2026)

| ID | Resultado | Situação |
|----|-----------|----------|
| M1 | 29 testes automatizados (regras, serviço, relatórios e widgets) executados no GitHub Actions | Meta atingida (100% passando) |
| M2 | `flutter analyze`: 0 erros e 0 avisos; apenas avisos informativos de depreciação do próprio Flutter | Meta atingida |
| M3 | `flutter build web --release` concluído no CI | Meta atingida |
| M4 | RN01–RN09 com ao menos um teste automatizado (RN09: `canClientCancel`) | Meta atingida |
| M5–M13 | Sem medição registrada no repositório até a entrega | Pendente — a executar antes da apresentação; tratado como desvio pelo risco R09 |

As métricas M1–M3 são verificáveis em cada execução do workflow **CI** no repositório.

## 9. Melhoria contínua

Defeitos e desvios são discutidos na reunião semanal (o que causou, como evitar). As lições aprendidas são registradas e consolidadas na conclusão do trabalho.

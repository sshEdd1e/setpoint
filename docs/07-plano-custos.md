# Planilha e Plano de Custos – SetPoint

**Versão:** 1.1 · **Data:** 04/12/2026
**Base:** "Gerenciamento dos Custos do Projeto" v1.0, EAP v1.0 e Cronograma v1.0
**Planilha:** [`planilha-custos.xlsx`](planilha-custos.xlsx) (com fórmulas)

## 1. Premissas

| Item | Premissa |
|------|----------|
| Equipe | 5 integrantes, 10 h/semana cada |
| Prazo | 8 semanas (12/10 a 04/12/2026) |
| Esforço | 400 h (mão de obra com valor econômico simulado, não pago) |
| Técnica | Estimativa *bottom-up* por pacote da EAP: custo = horas × valor/hora |
| Ferramentas | Gratuitas (Flutter, VS Code, Figma, GitHub, Trello, GanttProject) |
| Infraestrutura | Firebase (plano Spark gratuito) com provisão de R$ 80/mês |
| Equipamentos | Computadores e celulares próprios (sem custo de aquisição) |

## 2. Recursos humanos por pacote da EAP

| EAP | Pacote | Horas | R$/h | Custo |
|-----|--------|------:|-----:|------:|
| 1.1 | Gerenciamento do projeto | 30 | 40,00 | R$ 1.200,00 |
| 1.2 | Design UI/UX | 50 | 30,00 | R$ 1.500,00 |
| 1.3 | Desenvolvimento Flutter Web | 150 | 35,00 | R$ 5.250,00 |
| 1.4 | Backend e Firebase | 100 | 40,00 | R$ 4.000,00 |
| 1.5 | Testes e validação | 60 | 25,00 | R$ 1.500,00 |
| 1.6 | Entrega | 10 | 40,00 | R$ 400,00 |
| | **Total** | **400** | | **R$ 13.850,00** |

## 3. Demais custos

| Categoria | Item | Custo |
|-----------|------|------:|
| Licenças e ferramentas | Flutter/Dart, VS Code, Figma (gratuito), GitHub, Trello, GanttProject | R$ 0,00 |
| Infraestrutura | Firebase – provisão de R$ 80,00/mês × 2 meses | R$ 160,00 |
| Infraestrutura | Firebase Hosting (cota gratuita) | R$ 0,00 |
| Equipamentos | Computadores e celulares próprios | R$ 0,00 |
| Outros custos diretos | Materiais para testes de usabilidade | R$ 120,00 |
| Outros custos diretos | Comunicação e documentação digital | R$ 0,00 |

## 4. Orçamento consolidado

| Categoria | Valor |
|-----------|------:|
| Recursos humanos | R$ 13.850,00 |
| Licenças e ferramentas | R$ 0,00 |
| Infraestrutura e serviços | R$ 160,00 |
| Equipamentos | R$ 0,00 |
| Outros custos diretos | R$ 120,00 |
| **Subtotal (linha de base dos custos)** | **R$ 14.130,00** |
| Reserva de contingência (10%) | R$ 1.413,00 |
| **Orçamento total** | **R$ 15.543,00** |

- **Desembolso direto previsto:** R$ 280,00 (Firebase + testes de usabilidade), sem considerar a mão de obra simulada nem a contingência.
- **Reserva de contingência:** destinada aos riscos identificados (R03, R05, R09 — ≈ 40 h ao valor médio de R$ 34,63/h).
- **Nível de confiança:** médio. As horas foram detalhadas por atividade no cronograma, e as provisões do Firebase podem cair para R$ 0,00 se o consumo ficar na cota gratuita (o que se confirmou até a entrega do protótipo).

## 5. Custo por integrante

O valor/hora depende do pacote, então o custo de cada integrante resulta das atividades atribuídas no cronograma:

| Integrante | Horas | Custo (R$) |
|------------|------:|-----------:|
| Edson | 80 | 2.850,00 |
| Iasmin | 80 | 2.650,00 |
| Gabriel | 80 | 2.885,00 |
| Vitor | 80 | 2.385,00 |
| Erick | 80 | 3.080,00 |
| **Total** | **400** | **13.850,00** |

(Cálculo detalhado na aba "Custo por atividade" da planilha.)

## 6. Linha de base dos custos no tempo (curva S)

Valor planejado (VP) semanal da mão de obra, usando as horas por pacote do documento de tempo:

| Semana | VP semanal | VP acumulado |
|--------|-----------:|-------------:|
| S1 | R$ 1.750,00 | R$ 1.750,00 |
| S2 | R$ 1.840,00 | R$ 3.590,00 |
| S3 | R$ 1.790,00 | R$ 5.380,00 |
| S4 | R$ 1.855,00 | R$ 7.235,00 |
| S5 | R$ 1.815,00 | R$ 9.050,00 |
| S6 | R$ 1.715,00 | R$ 10.765,00 |
| S7 | R$ 1.575,00 | R$ 12.340,00 |
| S8 | R$ 1.510,00 | R$ 13.850,00 |

## 7. Controle dos custos

- Registro semanal das horas por atividade (planilha e Trello) e comparação com o planejado.
- Indicadores de valor agregado na reunião semanal: **VA** (valor agregado = % concluído × orçamento da atividade), **CR** (custo real = horas reais × R$/h), **IDC = VA/CR** e **IDP = VA/VP**. Ação corretiva se IDC ou IDP < 0,9.
- Uso da contingência registrado com o risco que a motivou.
- Mudanças de escopo só entram com solicitação de mudança avaliando custo e prazo.

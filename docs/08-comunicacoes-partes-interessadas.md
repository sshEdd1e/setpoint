# Comunicações e Partes Interessadas – SetPoint

**Versão:** 1.0 · **Data:** 06/12/2026
**Base:** Documento de Visão v1.1 (§2.3), Cronograma (A04, marcos M1–M9) e Plano de Riscos (R06, R07)

Documento complementar: o gerenciamento das comunicações e o das partes interessadas são áreas de conhecimento distintas do PMBOK. O primeiro define **como a informação circula**; o segundo, **quem influencia ou é afetado pelo projeto e como engajá-lo**.

## 1. Registro das partes interessadas

| Parte interessada | Papel no projeto | Poder | Interesse | Estratégia de engajamento |
|-------------------|------------------|:-----:|:---------:|---------------------------|
| Professor da disciplina | Patrocinador e avaliador; define o escopo (enunciado) e aceita as entregas | Alto | Alto | **Gerenciar de perto:** seguir o enunciado como fonte dos requisitos, tirar dúvidas em aula (R07), entregar nos marcos (30/10 e 06/12) |
| Proprietário do espaço | Usuário-chave do sistema (representado pelo enunciado) | Alto | Alto | **Gerenciar de perto:** requisitos do proprietário validados contra o enunciado e os cenários BDD |
| Clientes (atletas) | Usuários finais, sem login | Baixo | Alto | **Manter informados:** fluxo de reserva em até 3 passos, mensagens claras, finalidade dos dados informada (LGPD) |
| Equipe de projeto (5 integrantes) | Executores | Alto | Alto | **Gerenciar de perto:** papéis definidos no cronograma, reunião semanal, decisões registradas |
| Colegas e monitores com experiência em Flutter/Firebase | Consultados nas estimativas | Baixo | Baixo | **Monitorar/consultar:** opinião técnica nas estimativas (curva de aprendizado) |

## 2. Matriz de comunicações

| O quê | Para quem | Quando | Canal | Responsável |
|-------|-----------|--------|-------|-------------|
| Situação da semana: feito, a fazer, impedimentos, riscos | Equipe | Semanal, 30 min (A04) | Reunião | Edson (gerente) |
| Tarefas e responsáveis | Equipe | Contínuo | Trello | Cada integrante |
| Horas por atividade (planejado × realizado) | Equipe | Semanal | Planilha de horas | Cada integrante; consolidação: Edson |
| Código, documentos e histórico de versões | Equipe e professor | A cada entrega de trabalho | GitHub | Autor de cada commit |
| Resultado da análise, dos testes e do build | Equipe | A cada push (CI) | GitHub Actions | Vitor (qualidade) |
| Dúvidas sobre o enunciado | Professor | Conforme necessário | Aula/atendimento | Edson (R07) |
| Entregas formais | Professor | 30/10 e 06/12/2026 | Moodle | Edson |
| Demonstração do protótipo e lições aprendidas | Professor e turma | 11/12 e 15/12/2026 | Apresentação | Equipe |

## 3. Habilidades interpessoais e conflitos

- **Decisões registradas:** mudanças de escopo passam por solicitação de mudança e ficam documentadas (ex.: app móvel → web e cliente sem login, ver Riscos §5), o que evita "o combinado não foi esse".
- **Conflitos de prioridade** são resolvidos pelo critério do enunciado: requisito obrigatório vem antes de desejável (por isso as avaliações de usuários foram adiadas). A abordagem preferida é **colaborar/resolver o problema**, buscando consenso na reunião semanal; se não houver consenso, o gerente decide e registra.
- **Confiança e transparência:** cada integrante tem responsabilidades e horas visíveis no cronograma e na planilha, e cada commit no GitHub identifica o seu autor.
- **Indisponibilidade de integrantes** (R06) é comunicada na reunião semanal e tratada com reatribuição de tarefas.

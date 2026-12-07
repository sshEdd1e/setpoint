# SetPoint – Introdução e Conclusão do Trabalho

**Universidade Federal de Ouro Preto – UFOP · ICEA · DECSI**
**CSI405 – Gerência de Projetos de Software · Prof. Igor Muzetti Pereira · 2026/2**
**Equipe:** Edson Paschoal Neto, Erick Yuri Coura Paiva Rodrigues, Gabriel Soares Avelino, Iasmin Lessa Ghirlinzone e Vitor Gomes Ferreira
**Repositório:** https://github.com/sshEdd1e/setpoint

---

## Introdução

Este trabalho aplica os conceitos de gerência de projetos do Guia PMBOK ao planejamento e à execução do **SetPoint**, um sistema web, desenvolvido em **Flutter** com **Firebase**, para agendamento de quadras de tênis.

O sistema atende dois tipos de usuários. O **cliente** consulta as quadras e os horários livres e agenda 1 hora de jogo informando apenas nome completo e telefone, sem criar conta, com limite de 2 horários por dia. O **proprietário** faz login, cadastra e disponibiliza as quadras, consulta os agendamentos e gera relatórios de locações por período, identificando os clientes.

O planejamento foi feito de forma iterativa (elaboração progressiva): a primeira linha de base do escopo (Visão v1.0) previa um aplicativo móvel e cadastro de clientes; ao confrontá-la com o enunciado, a equipe abriu uma solicitação de mudança e revisou visão, requisitos, EAP, cronograma, riscos e custos para um sistema **web** e um cliente **sem login**. Essa revisão está registrada como uma questão (risco que se concretizou) no plano de riscos.

Os artefatos deste documento são:

1. **Documento de Visão** – propósito, usuários, necessidades, premissas, restrições e funcionalidades de alto nível.
2. **Documento de Requisitos** – requisitos funcionais, não funcionais, regras de negócio e rastreabilidade.
3. **Estrutura Analítica do Projeto (EAP)** – entregas e pacotes de trabalho com o dicionário da EAP.
4. **Cronograma** – atividades, dependências, durações, responsáveis, marcos, Gantt e caminho crítico.
5. **Plano de Gerenciamento dos Riscos** – identificação, análise qualitativa, respostas e monitoramento.
6. **Plano de Gerenciamento da Qualidade** – padrões, métricas, garantia e controle da qualidade.
7. **Planilha e Plano de Custos** – estimativa *bottom-up*, orçamento, contingência, curva S e controle.
8. **Comunicações e Partes Interessadas** (complementar) – registro das partes interessadas, matriz de comunicações e tratamento de conflitos.

Os documentos foram construídos para serem **coerentes entre si**: os seis pacotes da EAP (400 h) são os mesmos do cronograma e da planilha de custos (R$ 13.850,00 de mão de obra, R$ 15.543,00 com contingência); os riscos e as métricas de qualidade se apoiam no escopo, nas datas e nas reservas de tempo e de custo definidas.

---

## Conclusão

O trabalho mostrou, na prática, que o planejamento é tão importante quanto a programação. Os principais aprendizados do grupo foram:

- **Integração entre os planos:** mudar uma premissa (app móvel → web; cliente com cadastro → sem login) afetou requisitos, EAP, cronograma, riscos e custos ao mesmo tempo. Manter uma única fonte de horas (400 h por pacote da EAP) tornou essas revisões possíveis sem inconsistências.
- **Escopo é o que protege o prazo:** com a equipe já no limite de 10 h/semana por pessoa, a única alavanca real contra atrasos foi cortar escopo (avaliações de usuários foram adiadas), exatamente como o plano de contingência previa.
- **Gerenciar riscos é agir antes:** riscos técnicos de alto grau (concorrência de reservas, regras de segurança do Firebase) foram tratados com prevenção — transações no banco, regras por papel e testes automatizados — e o modo demonstração reduziu a dependência de serviços externos na apresentação.
- **Qualidade planejada custa menos — e integrar cedo também:** isolar as regras de negócio em `BookingRules`/`BookingService` permitiu testá-las sem tela nem banco (28 testes automatizados passando no GitHub Actions, análise sem erros e build web aprovado). Por outro lado, o grupo concentrou a integração do código no repositório e a configuração do CI na reta final. A lição aprendida é configurar o CI e integrar no GitHub desde a primeira semana, para que os problemas apareçam quando ainda são baratos de corrigir.
- **Revisar a coerência antes de entregar:** a revisão final cruzando EAP, cronograma, custos, riscos e qualidade encontrou inconsistências (dependências do cronograma, uma regra de negócio sem teste, o link do repositório ainda como exemplo) que foram corrigidas antes da entrega.
- **Comunicação e confiança:** reuniões curtas e frequentes, decisões registradas e divisão clara de responsabilidades (inclusive nos commits de cada integrante) reduziram conflitos e retrabalho.
- **Trabalho em equipe e dependência entre as partes:** conciliar o tempo e a disponibilidade de cada integrante foi um dos maiores desafios, pois cada pessoa tinha provas e outras entregas e o cronograma nem sempre acompanhou a realidade. Como cada parte do sistema depende das outras (os agendamentos e relatórios do proprietário usam serviços, rotas e componentes feitos pelos colegas), aprendemos a atualizar o código com o do grupo e a conferir se o que cada tarefa usa já existe e funciona como esperado antes de integrar.

Como evolução, o grupo sugere: avaliações de usuários, confirmação de reserva por SMS/WhatsApp, pagamento on-line e suporte a vários estabelecimentos.

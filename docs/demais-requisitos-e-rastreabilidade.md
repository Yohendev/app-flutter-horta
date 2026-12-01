# Demais Requisitos, Histórias de Usuário e Matriz de Rastreabilidade

**Projeto:** Horta em Casa (`app-flutter-horta`)  
**Repositório:** `https://github.com/Yohendev/app-flutter-horta`

---

## 1. Catálogo Consolidado de Requisitos Funcionais (RF)

Reúne os requisitos levantados no 1º Ciclo (`RF-01` a `RF-08`) e os requisitos funcionais derivados da evolução do aplicativo (lista de desejos, tratamento/reavaliação, arquivamento e guia interativo):

| ID | Descrição ("O sistema deve...") | Origem / Stakeholder | Prioridade (MoSCoW) | Situação Atual |
| :--- | :--- | :--- | :---: | :--- |
| **RF01** | Permitir que o usuário cadastre (pelo catálogo ou cadastro livre), visualize, acompanhe e arquive plantas de sua horta pessoal. | Entrevista / ST-01 | Must Have | **Implementado** (`lib/pages/plants_page.dart`, `lib/pages/plant_detail_page.dart`, `lib/modelos_horta.dart`) |
| **RF02** | Disponibilizar um catálogo de hortaliças (20 espécies locais + enriquecimento online via Growstuff/Wikimedia) com pesquisa textual (insensível a acentos/caixa) e filtros por ambiente de cultivo e categoria. | Análise de Documentos / ST-02, ST-03 | Must Have | **Implementado** (`lib/data/catalogo_hortalicas*.dart`, `lib/data/catalogo_api_service.dart`, `lib/controllers/catalogo_controller.dart`) |
| **RF03** | Permitir a captura de foto foliar pela câmera do dispositivo e o envio para análise visual por IA, com mensagem clara e alternativa manual/nova tentativa quando a imagem não puder ser processada. | Brainstorming / ST-01, ST-02 | Should Have | **Implementado** (`lib/pages/scanner_page.dart`, `lib/services/gemini_plant_service.dart`, `lib/services/groq_plant_service.dart`) |
| **RF04** | Exibir e gerenciar a rotina diária de cuidados (rega, luz e nutrição) com alternância de status sincronizada entre telas e preparação para alertas/lembretes periódicos mesmo offline. | Análise de Tarefas / ST-01 | Must Have | **Parcialmente implementado** (controle de rega, luz e vencimento prontos; notificações push/locais do SO previstas para próxima fase) |
| **RF05** | Exibir a ficha técnica essencial da hortaliça (foto, nome popular e científico, descrição, luminosidade, temperatura recomendada, tempo de colheita e dicas de solo/vaso), além de dados complementares quando disponíveis. | Especialista + PO / ST-02, ST-06, ST-07 | Should Have | **Implementado** (`lib/pages/ficha_hortalica_page.dart`, `lib/pages/plant_detail_page.dart`) |
| **RF06** | Disponibilizar central educativa estruturada em guias passo a passo, artigos de exploração e catálogo categorizado de problemas/pragas (Folhas, Plantas, Caule, Flores, Frutas e Pragas) com causas, tratamento e prevenção. | Processo de Negócio / ST-02, ST-03 | Could Have | **Implementado** (`lib/pages/care_guide_page.dart`, `assets/conteudo_guia/*.json`, `lib/widgets/artigo_guia_sheet.dart`, `lib/widgets/explorador_diagnostico_sheet.dart`) |
| **RF07** | Apresentar orientação de época de semeadura/calendário agrícola por meses do ano conforme dados agronômicos da espécie. | Regras de Negócio / ST-03 | Could Have | **Parcialmente implementado** (meses de semeadura mapeados em `CatalogoApiService` e `HortalicaCatalogo`; calendário regional completo planejado) |
| **RF08** | Permitir o diagnóstico preliminar de deficiências e doenças por foto da folha, validando correspondência com os artigos cadastrados, exibindo recomendações e registrando o histórico na planta. | Brainstorming / ST-01, ST-04 | Should Have | **Implementado** (`lib/pages/scanner_page.dart`, `lib/controllers/diagnostico_controller.dart`, `lib/diagnostico_saude.dart`) |
| **RF09** | Permitir favoritar hortaliças do catálogo na "Lista de Desejos" e movê-las diretamente para o cultivo ativo com seleção de fase de crescimento. | Evolução MVP / ST-01, ST-02 | Could Have | **Implementado** (`lib/controllers/catalogo_controller.dart`, `lib/pages/plants_page.dart`, `lib/pages/ficha_hortalica_page.dart`) |
| **RF10** | Permitir registrar tratamento vinculado a um diagnóstico com deficiência ativa e realizar reavaliação visual posterior para confirmar recuperação ou persistência do problema. | Modelagem UML (UC-07 / Estados) / ST-01 | Must Have | **Implementado** (`lib/modelos_horta.dart`, `lib/pages/plant_detail_page.dart`, `lib/pages/scanner_page.dart`) |

---

## 2. Regras de Negócio (RN)

As regras abaixo governam o comportamento do sistema e estão implementadas diretamente no domínio (`lib/modelos_horta.dart`, `lib/diagnostico_saude.dart`), nos controladores (`lib/controllers/`) e validadas pelos testes automatizados:

| ID | Regra de Negócio | Onde é Aplicada no Sistema |
| :--- | :--- | :--- |
| **RN01** | **Unicidade de Identificadores:** Toda entidade de domínio (`Jardineiro`, `Horta`, `Planta`, `EspeciePlanta`, `TarefaCuidado`, `GuiaCuidado`, `Diagnostico`, `Tratamento`, `ImagemEscaneada`, `AchadoDiagnostico`, `Deficiencia`) recebe um identificador único no padrão **UUID v4** na criação. | `lib/modelos_horta.dart` (`_uuid`) |
| **RN02** | **Normalização da Data de Plantio:** A `dataPlantio` da planta armazena apenas a data civil (meia-noite local, sem componente de hora), garantindo consistência no cálculo de dias de cultivo. | `lib/modelos_horta.dart` (`Planta._`) |
| **RN03** | **Cálculo de Estado por Tarefas Vencidas:** Uma tarefa pendente conta como vencida quando `previstaPara <= agora`. Se existir qualquer tarefa vencida em planta sem deficiência ativa, o estado deriva automaticamente para `precisaDeCuidado`; ao concluir a última pendência vencida, retorna a `saudavel`. Reabrir uma tarefa vencida volta imediatamente o estado para `precisaDeCuidado`. | `lib/modelos_horta.dart` (`TarefaCuidado.estaVencida`, `Planta.statusSaude`) |
| **RN04** | **Idempotência de Conclusão de Tarefa:** Concluir uma tarefa já concluída preserva o carimbo original `concluidaEm`; reabrir a tarefa limpa `concluidaEm` para `null`. | `lib/modelos_horta.dart` (`TarefaCuidado.concluir`, `reabrir`) |
| **RN05** | **Ciclo de Vida e Exclusividade do Escaneamento:** Uma planta só pode iniciar novo diagnóstico (`podeEscanear`) quando não há análise aberta e seu estado atual é `saudavel`, `precisaDeCuidado` ou `emRecuperacao`. Plantas em estado `comDeficiencia`, `emDiagnostico` ou `arquivada` não podem ser escaneadas novamente sem cumprir a transição exigida. | `lib/modelos_horta.dart` (`Planta.podeEscanear`, `iniciarDiagnostico`) |
| **RN06** | **Relação 1:1 entre Imagem e Diagnóstico e Histórico Imutável:** Cada diagnóstico possui exatamente uma `ImagemEscaneada` e zero ou mais `AchadoDiagnostico`. Novos escaneamentos nunca sobrescrevem diagnósticos anteriores; o histórico completo é preservado na planta. | `lib/modelos_horta.dart` (`Diagnostico`), `Diagramas/02-caso-de-uso-critico.md` |
| **RN07** | **Faixa Válida de Confiança:** Todo achado de diagnóstico deve possuir grau de confiança finito no intervalo fechado `[0.0, 1.0]`. Valores fora dessa faixa (`< 0`, `> 1`, `NaN`, `Infinity`) são rejeitados com `RangeError`. | `lib/modelos_horta.dart` (`Diagnostico.adicionarAchado`) |
| **RN08** | **Finalização Obrigatória e Definitiva de Diagnóstico:** Um diagnóstico aberto não pode ser finalizado mantendo o status `emAnalise`, nem pode ser finalizado duas vezes. Ao concluir sem achados, limpa `_deficienciaAtiva`; ao concluir com achados, define a deficiência ativa da planta. Resultados `inconclusivo` ou `falhou` não sobrescrevem um estado anterior de recuperação. | `lib/modelos_horta.dart` (`Diagnostico.finalizar`) |
| **RN09** | **Tratamento Obrigatório para Recuperação:** Só é permitido registrar tratamento quando a planta está em estado `comDeficiencia`, vinculando-o exatamente ao diagnóstico da `_deficienciaAtiva` e com descrição não vazia. Ao registrar o tratamento, o estado transita para `emRecuperacao`. | `lib/modelos_horta.dart` (`Planta.registrarTratamento`) |
| **RN10** | **Arquivamento Preservando Histórico:** Uma planta só pode ser arquivada nos estados `saudavel`, `precisaDeCuidado`, `comDeficiencia` ou `emRecuperacao` (não durante `emDiagnostico`). O arquivamento congela o último `statusSaude`, encerra eventual reavaliação aberta como `falhou`, remove a planta de `plantasAtivas`, preserva o histórico na sessão e bloqueia novas alterações na planta. | `lib/modelos_horta.dart` (`Planta.arquivar`, `_exigirAtiva`) |
| **RN11** | **Limite de Tentativas no Reconhecimento por IA:** O `DiagnosticoController` contabiliza falhas consecutivas quando a IA retorna `nao_e_planta`, `saudavel` ou `desconhecida` (ou doença ausente na lista de artigos). Nas 2 primeiras falhas solicita nova foto; ao atingir **3 tentativas (`maxTentativas = 3`)**, exibe o aviso final de doença não reconhecida e reinicia o contador. | `lib/controllers/diagnostico_controller.dart` |
| **RN12** | **Integridade entre Lista de Desejos e Cultivo Ativo:** Ao mover uma hortaliça do catálogo para o cultivo ativo (`marcarEmCultivo`), ela é automaticamente removida dos favoritos/lista de desejos e inicializada na fase `FaseCrescimento.semeadura` (caso ainda não tenha fase definida). | `lib/controllers/catalogo_controller.dart` (`marcarEmCultivo`) |
| **RN13** | **Preservação de Dados Enriquecidos e Filtro de Cultivo:** Um retorno de fallback local da carga inicial do catálogo nunca sobrescreve dados já enriquecidos online por uma busca prévia. Além disso, resultados remotos do catálogo são filtrados para descartar itens não relacionados a hortaliças cultiváveis (`_validaComoHortalica`). | `lib/controllers/catalogo_controller.dart`, `lib/data/catalogo_api_service.dart` |
| **RN14** | **Não Duplicação de Vínculos entre Espécies e Guias:** Recomendar o mesmo `GuiaCuidado` mais de uma vez para a mesma `EspeciePlanta` mantém vínculo único bidirecional (conjunto `Set`), permitindo compartilhamento entre múltiplas espécies sem duplicidade. | `lib/modelos_horta.dart` (`EspeciePlanta.recomendarGuia`) |

---

## 3. Requisitos de Domínio (RD)

Os requisitos de domínio refletem leis, conhecimentos agronômicos e princípios botânicos próprios da horticultura doméstica:

| ID | Descrição do Requisito de Domínio | Fonte | Relação com o Sistema |
| :--- | :--- | :--- | :--- |
| **RD01** | **Parâmetros Agronômicos e Sazonais:** O sistema deve considerar parâmetros técnicos validados de horticultura (necessidade de luminosidade, faixa de temperatura ideal, frequência de rega, espaçamento, germinação, ciclo até colheita e meses de semeadura) para orientar o cultivo doméstico. | 1º Ciclo (`RD-01`) / Manuais Embrapa e Growstuff | `lib/data/catalogo_hortalicas*.dart`, `lib/data/catalogo_api_service.dart`, `lib/modelos/hortalica_catalogo.dart` |
| **RD02** | **Classificação de Fases Fenológicas:** O acompanhamento do desenvolvimento das hortaliças deve respeitar as fases biológicas do cultivo doméstico: `Semeadura`, `Vegetativo`, `Floração` e `Frutificação`. | Conhecimento Agronômico / 1º Ciclo (`US-02`) | `enum FaseCrescimento` em `lib/modelos/hortalica_catalogo.dart` |
| **RD03** | **Taxonomia Botânica (Nomenclatura Popular e Científica):** Cada espécie do catálogo e do cultivo deve suportar a associação entre o nome popular (ex.: *Alface crespa*) e o nome científico binomial (ex.: *Lactuca sativa*), evitando ambiguidade entre variedades. | Botânica / Catálogo Agrícola | `EspeciePlanta` (`lib/modelos_horta.dart`) e `HortalicaCatalogo` (`lib/modelos/hortalica_catalogo.dart`) |
| **RD04** | **Categorização de Hortaliças e Ambientes de Cultivo:** As hortaliças devem ser classificadas por parte aproveitada (`Folhas`, `Ervas`, `Frutos`, `Raízes`) e compatibilidade de ambiente (`Indoor/Interno` e `Externo`) com nível de dificuldade (`Fácil`, `Médio`, `Avançado`). | Horticultura Urbana / ST-02, ST-06 | `lib/modelos/hortalica_catalogo.dart` |
| **RD05** | **Taxonomia Fitossanitária por Órgão Vegetal:** O diagnóstico consultivo de doenças e pragas deve organizar sintomas por estrutura da planta (`Folhas`, `Plantas`, `Caule`, `Flores`, `Frutas` e `Pragas`), apresentando sintomas visuais, principais causas, tratamento e prevenção. | Fitopatologia / Guia de Cuidados | `assets/conteudo_guia/diagnostico_*.json` e `lib/widgets/explorador_diagnostico_sheet.dart` |
| **RD06** | **Caráter Orientativo do Diagnóstico (Responsabilidade Técnica):** O diagnóstico visual produzido pelo aplicativo tem caráter estritamente orientativo de cuidado doméstico e não substitui avaliação agronômica profissional em caso de risco sanitário ou perda de cultivo. | Caso de Uso Crítico (`UC-07`) / ST-06 | `ControladorDiagnosticoUC07.avisoAgronomico` em `lib/diagnostico_saude.dart` |

---

## 4. Restrições do Projeto (RST)

| ID | Categoria | Descrição da Restrição | Impacto no Projeto |
| :--- | :--- | :--- | :--- |
| **RST01** | **Tecnológica** | O aplicativo deve ser desenvolvido em **Flutter / Dart** (`sdk: ^3.13.3`) utilizando Material 3, mantendo base única para Android, Windows e Web. | Define bibliotecas compatíveis (`http`, `camera`, `image_picker`, `flutter_dotenv`) e estrutura de testes (`flutter_test`). |
| **RST02** | **Arquitetural (Sem Backend Próprio no MVP)** | No ciclo acadêmico atual, a aplicação opera no padrão **Mobile-to-Cloud (API-First)** sem servidor de backend próprio, consumindo diretamente as APIs externas (Growstuff, Wikimedia, Google Gemini e Groq). | Simplifica infraestrutura e entrega do MVP; exige migração de chaves para um proxy backend antes de publicação comercial em lojas. |
| **RST03** | **Armazenamento no Protótipo** | Os dados dinâmicos da horta do usuário são mantidos em memória durante a sessão do aplicativo; persistência local em banco de dados (SQLite/Drift) e sincronização em nuvem pertencem ao roadmap futuro. | Reduz escopo inicial para validação rápida de UX e regras de domínio; reinicializações restauram o estado inicial demonstrativo. |
| **RST04** | **Privacidade e Conformidade (LGPD)** | O tratamento de dados pessoais e fotos enviadas para APIs de IA deve respeitar a Lei Geral de Proteção de Dados (consentimento, finalidade clara e não exposição de credenciais no código-fonte). | Exige proteção rigorosa do `.env` via `.gitignore` e tráfego criptografado via HTTPS/TLS. |
| **RST05** | **Hardware e Permissões** | A captura real de foto exige dispositivo com câmera física e permissão concedida pelo sistema operacional; em emuladores sem câmera ou ambiente de teste, o app deve acionar o fluxo simulado. | Garante testabilidade contínua e usabilidade mesmo em desktops/emuladores sem webcam. |
| **RST06** | **Cotas e Limites de APIs Externas** | As APIs de terceiros (Growstuff, Wikimedia, Gemini e Groq) possuem limites de taxa (*rate limits*), latência variável e disponibilidade externa fora do controle da equipe. | Impõe uso de timeouts (8s/6s), cache local em memória (`_cache`) e fallback para 20 hortaliças + 8 JSONs locais empacotados. |
| **RST07** | **Diretriz Visual (Design System)** | Todas as telas devem preservar rigorosamente a identidade visual botânica aprovada (paleta `#FFE04E`, `#97BA7F`, `#F9998D`, `#F6A882`, `#23352B`, `#F8F8F3`, `#FFFFFF` e cards orgânicos). | Garante unidade estética entre entregas feitas por diferentes integrantes da equipe. |
| **RST08** | **Notificações Locais em Escopo Futuro** | O disparo nativo em segundo plano de notificações agendadas no sistema operacional (`flutter_local_notifications`) está mapeado nos requisitos e no modelo de tarefas, mas previsto para ciclo posterior ao protótipo atual. | Mantém a lógica de vencimento de cuidados testável hoje e desacoplada da infraestrutura de alarmes do SO. |

---

## 5. Histórias de Usuário (US), Avaliação INVEST e Critérios de Aceite

### 5.1 Catálogo de Histórias de Usuário

As histórias `US01` a `US08` correspondem ao 1º Ciclo do Projeto Integrador, complementadas por `US09` e `US10` que documentam funcionalidades essenciais incorporadas ao aplicativo:

| ID | Título | História de Usuário ("Como... Quero... Para...") | Requisitos Atendidos | Prioridade (MoSCoW) |
| :--- | :--- | :--- | :--- | :---: |
| **US01** | CRUD de Plantas do Usuário | **Como** usuário do aplicativo, **quero** cadastrar, visualizar, editar e arquivar/remover os registros das minhas plantas na horta pessoal **para** ter controle total sobre o que estou cultivando no meu espaço. | `RF01`, `RNF07`, `RN01`, `RN10` | Must Have |
| **US02** | Registro do Estado de Plantio | **Como** jardineiro/cultivador, **quero** registrar a data de plantio, a fase atual de crescimento e o histórico da última rega **para** acompanhar a evolução de cada planta e manter suas rotinas de cuidado atualizadas. | `RF01`, `RF04`, `RD01`, `RD02`, `RN02` | Must Have |
| **US03** | Reconhecimento e Diagnóstico por Foto (IA) | **Como** usuário que não conhece a espécie ou o problema exato de uma folha, **quero** tirar uma foto da planta para que a IA a analise **para** obter diagnóstico preliminar e recomendações rápidas sem pesquisar manualmente. | `RF03`, `RF08`, `RNF01`, `RN05`, `RN11`, `RD06` | Should Have |
| **US04** | Aba de Interesses (Lista de Desejos) | **Como** usuário planejando minhas próximas produções, **quero** acessar uma seção dedicada de "Lista de Desejos" com as hortaliças que favoritei **para** visualizar e iniciar rapidamente o cultivo das espécies que pretendo plantar. | `RF09`, `RF02`, `RN12` | Could Have |
| **US05** | Notificação e Rotina de Rega | **Como** usuário com rotina corrida, **quero** acompanhar pendências e receber lembretes agendados de rega adequados à espécie **para** não esquecer de regar minhas plantas e mantê-las saudáveis. | `RF04`, `RNF11`, `RN03`, `RN04` | Must Have |
| **US06** | Notificação de Adubação | **Como** horticultor em busca de boa produtividade, **quero** receber lembretes periódicos e configuráveis de adubação/nutrição para cada espécie **para** fornecer os nutrientes certos no tempo correto sem sobrecarregar a planta. | `RF04`, `RNF11`, `RN03` | Could Have |
| **US07** | Alerta de Tempo de Colheita | **Como** cultivador aguardando a colheita, **quero** acompanhar o ciclo estimado e ser avisado quando a planta atingir o período ideal **para** colher minhas hortaliças no ápice de qualidade e sabor. | `RF04`, `RF05`, `RF07`, `RD01` | Should Have |
| **US08** | Listagem e Busca de Hortaliças | **Como** usuário navegando na tela inicial, **quero** ver um catálogo intuitivo de hortaliças com foto, nome, descrição e busca textual **para** explorar facilmente as opções de plantas disponíveis. | `RF02`, `RF05`, `RNF02`, `RNF03`, `RNF10` | Must Have |
| **US09** | Guia Interativo e Diagnóstico por Categorias | **Como** jardineiro iniciante, **quero** ler guias práticos, artigos de exploração e consultar doenças/pragas filtradas por parte da planta **para** aprender boas práticas de cultivo e tratar sintomas mesmo sem internet. | `RF06`, `RNF03`, `RNF10`, `RD05` | Could Have |
| **US10** | Tratamento e Reavaliação de Planta com Deficiência | **Como** cultivador cuidando de uma planta com deficiência diagnosticada, **quero** registrar o tratamento aplicado e reavaliá-la depois **para** acompanhar sua recuperação até retornar ao estado saudável. | `RF10`, `RN06`, `RN08`, `RN09` | Must Have |

### 5.2 Resumo da Avaliação INVEST (1º Ciclo + Ajustes)

| História | I | N | V | E | S | T | Observação / Ajuste Realizado |
| :--- | :-: | :-: | :-: | :-: | :-: | :-: | :--- |
| **US01** | ✗ | ✓ | ✓ | ✓ | ✗ | ✓ | Épico amplo; quebrado em fluxos menores (cadastrar, visualizar detalhes, arquivar). |
| **US02** | ✗ | ✓ | ✓ | ✓ | ✓ | ✓ | Sequenciada após a base de cadastro de plantas (`US01`). |
| **US03** | ✗ | ✓ | ✓ | ✗ | ✗ | ✓ | Separada entre camada de interface/câmera (`scanner_page.dart`), controlador (`diagnostico_controller.dart`) e serviços de IA (`gemini_plant_service.dart`). |
| **US04** | ✗ | ✓ | ✓ | ✓ | ✓ | ✓ | Implementada após o catálogo base (`US08`) suportar ação de favoritar. |
| **US05** | ✗ | ✓ | ✓ | ✓ | ✓ | ✓ | Lógica de tarefas/vencimento entregue no domínio; agendador nativo de notificações planejado para próxima etapa. |
| **US06** | ✗ | ✓ | ✓ | ✓ | ✓ | ✓ | Tipo `TipoCuidado.nutricao` previsto no domínio para reutilizar a mesma base da `US05`. |
| **US07** | ✗ | ✓ | ✓ | ✓ | ✓ | ✓ | Tempo estimado de colheita exibido na ficha técnica; disparo automático vinculado à evolução de notificações. |
| **US08** | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | Aprovada integralmente em todos os critérios INVEST e entregue no MVP. |
| **US09** | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | Independente de rede (JSONs locais em `assets/conteudo_guia/`), pequena e totalmente testável. |
| **US10** | ✗ | ✓ | ✓ | ✓ | ✓ | ✓ | Sequenciada após `US01` e `US03`; integralmente coberta por testes de domínio e widget. |

### 5.3 Critérios de Aceite Principais (Gherkin / BDD)

```gherkin
Funcionalidade: Diagnóstico Visual de Planta por Foto (IA)
  Cenário: Identificação de doença listada nos artigos
    Dado que o usuário abriu o scanner para uma planta em estado escaneável
    E captura uma foto nítida de uma folha com sintomas
    Quando o serviço de IA retorna status "doente" com doença correspondente aos artigos
    Então o sistema deve exibir o diálogo de confirmação da doença reconhecida
    E registrar o diagnóstico no histórico da planta com recomendações de manejo

  Cenário: Imagem ilegível ou doença não reconhecida após 3 tentativas
    Dado que o usuário captura uma foto sem planta visível ou fora de foco
    Quando o controlador avalia 3 falhas consecutivas na análise
    Então o sistema deve exibir aviso informando que a doença não foi reconhecida
    E reiniciar o contador de tentativas permitindo nova captura ou consulta manual

Funcionalidade: Rotina de Rega e Sincronização entre Telas
  Cenário: Registro de rega refletido na Home e na tela de Detalhes
    Dado que a planta "Alface crespa" possui tarefa de rega pendente
    Quando o usuário ativa o interruptor de rega na tela inicial
    Então o status deve atualizar para "Planta regada" na tela inicial e na tela de detalhes
    E ao tocar em "Desfazer rega", o status deve retornar para "Precisa ser regada"

Funcionalidade: Catálogo de Hortaliças e Lista de Desejos
  Cenário: Favoritar hortaliça e mover para o cultivo ativo
    Dado que o usuário pesquisa "Manjericão" no catálogo da tela inicial
    Quando abre a ficha técnica, adiciona à lista de desejos e aciona "Cultivar" na aba Plantas
    Então a hortaliça deve sair da lista de desejos e aparecer no cultivo ativo
```

---

## 6. Matriz de Rastreabilidade (Requisitos × Modelagem × Implementação × Testes)

Esta matriz conecta de ponta a ponta os **Requisitos (`RF`, `RNF`, `RN`, `RD`)**, as **Histórias de Usuário (`US`)**, os **Artefatos de Modelagem UML (`Diagramas/`)**, os **Arquivos de Implementação (`lib/`, `assets/`)** e os **Casos de Teste (`test/`)**:

| ID Requisito | História / Origem | Modelagem UML Relacionada | Implementação no Código | Validação / Casos de Teste | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **RF01** | `US01`, `US02` / ST-01 | `01-casos-de-uso.md` (`UC-01`, `UC-02`, `UC-03`); `03-diagrama-de-classes.md` (`Horta`, `Planta`, `EspeciePlanta`); `05-diagrama-de-estados.md`; `06-diagrama-de-componentes-codigo.md` | `lib/modelos_horta.dart`, `lib/pages/home_page.dart`, `lib/pages/plants_page.dart`, `lib/pages/plant_detail_page.dart`, `lib/shell/garden_shell.dart` | `CT01`, `CT12`, `CT13`, `CT14`, `CT18`, `CT23` (`test/modelos_horta_test.dart`, `test/widget_test.dart`) | **Implementado** |
| **RF02** | `US08` / ST-02, ST-03 | `01-casos-de-uso.md` (`UC-02`); `03-diagrama-de-classes.md` (`HortalicaCatalogo`) | `lib/data/catalogo_hortalicas*.dart`, `lib/data/catalogo_api_service.dart`, `lib/controllers/catalogo_controller.dart`, `lib/widgets/catalogo_widgets.dart`, `assets/hortalicas/*.jpg` | `CT07`, `CT08`, `CT13`, `CT14`, `CT16` (`test/catalogo_controller_test.dart`, `test/widget_test.dart`) | **Implementado** |
| **RF03** | `US03` / ST-01, ST-02 | `01-casos-de-uso.md` (`UC-06`, `UC-07`); `02-caso-de-uso-critico.md`; `04-diagrama-de-sequencia.md` | `lib/pages/scanner_page.dart`, `lib/services/gemini_plant_service.dart`, `lib/services/groq_plant_service.dart`, `lib/services/resultado_analise.dart` | `CT21`, `CT22`, `CT24` (`test/widget_test.dart`, teste manual com câmera/API) | **Implementado** |
| **RF04** | `US05`, `US06` / ST-01 | `01-casos-de-uso.md` (`UC-04`, `UC-09`, `UC-10`); `03-diagrama-de-classes.md` (`TarefaCuidado`, `TipoCuidado`); `05-diagrama-de-estados.md` | `lib/modelos_horta.dart`, `lib/pages/home_page.dart`, `lib/pages/plant_detail_page.dart`, `lib/pages/profile_page.dart` | `CT01`, `CT04`, `CT19`, `CT20`, `CT22` (`test/modelos_horta_test.dart`, `test/widget_test.dart`) | **Parcial** (rotina pronta; notificações SO futuras) |
| **RF05** | `US07`, `US08` / ST-02, ST-06 | `01-casos-de-uso.md` (`UC-03`); `03-diagrama-de-classes.md` (`EspeciePlanta`, `HortalicaCatalogo`) | `lib/pages/ficha_hortalica_page.dart`, `lib/pages/plant_detail_page.dart`, `lib/modelos/hortalica_catalogo.dart` | `CT15`, `CT17`, `CT19` (`test/widget_test.dart`) | **Implementado** |
| **RF06** | `US09` / ST-02, ST-03 | `01-casos-de-uso.md` (`UC-05`); `03-diagrama-de-classes.md` (`GuiaCuidado`); `06-diagrama-de-componentes-codigo.md` (`CareGuidePage`) | `lib/pages/care_guide_page.dart`, `lib/data/conteudo_guia.dart`, `lib/modelos/conteudo_guia.dart`, `lib/widgets/artigo_guia_sheet.dart`, `lib/widgets/explorador_diagnostico_sheet.dart`, `assets/conteudo_guia/*.json` | `CT02`, `CT09`, `CT10`, `CT11`, `CT12` (`test/modelos_horta_test.dart`, `test/care_guide_test.dart`) | **Implementado** |
| **RF07** | `US07` / ST-03 | `03-diagrama-de-classes.md` (`HortalicaCatalogo`) | `lib/data/catalogo_api_service.dart` (`mesesSemeadura`), `lib/modelos/hortalica_catalogo.dart` | `CT08` (`test/catalogo_controller_test.dart`) | **Parcial** (campo pronto; tela calendário futura) |
| **RF08** | `US03` / ST-01, ST-04 | `01-casos-de-uso.md` (`UC-07`, `UC-08`); `02-caso-de-uso-critico.md`; `03-diagrama-de-classes.md` (`Diagnostico`, `ImagemEscaneada`, `AchadoDiagnostico`, `Deficiencia`); `04-diagrama-de-sequencia.md` | `lib/pages/scanner_page.dart`, `lib/controllers/diagnostico_controller.dart`, `lib/diagnostico_saude.dart`, `lib/modelos_horta.dart` | `CT03`, `CT05`, `CT21`, `CT22` (`test/modelos_horta_test.dart`, `test/widget_test.dart`) | **Implementado** |
| **RF09** | `US04` / ST-01, ST-02 | `01-casos-de-uso.md` (`UC-02`); `06-diagrama-de-componentes-codigo.md` (`PlantsPage`, `_WishlistRow`) | `lib/controllers/catalogo_controller.dart`, `lib/pages/plants_page.dart`, `lib/pages/ficha_hortalica_page.dart` | `CT08`, `CT17` (`test/catalogo_controller_test.dart`, `test/widget_test.dart`) | **Implementado** |
| **RF10** | `US10` / ST-01 | `03-diagrama-de-classes.md` (`Tratamento`, `Diagnostico`); `05-diagrama-de-estados.md` (`ComDeficiencia -> EmRecuperacao -> Saudavel`) | `lib/modelos_horta.dart`, `lib/pages/plant_detail_page.dart`, `lib/pages/scanner_page.dart` | `CT06`, `CT22` (`test/modelos_horta_test.dart`, `test/widget_test.dart`) | **Implementado** |
| **RN01–RN10** | Domínio / UC-07 | `02-caso-de-uso-critico.md`, `03-diagrama-de-classes.md`, `05-diagrama-de-estados.md` | `lib/modelos_horta.dart`, `lib/diagnostico_saude.dart` | `CT01` a `CT06`, `CT22` (`test/modelos_horta_test.dart`, `test/widget_test.dart`) | **Implementado** |
| **RN11–RN14** | Controladores / Guia | `04-diagrama-de-sequencia.md`, `03-diagrama-de-classes.md` | `lib/controllers/diagnostico_controller.dart`, `lib/controllers/catalogo_controller.dart`, `lib/data/catalogo_api_service.dart`, `lib/modelos_horta.dart` | `CT02`, `CT07`, `CT08`, `CT17` | **Implementado** |
| **RD01–RD06** | Agronomia / LGPD | `02-caso-de-uso-critico.md`, `03-diagrama-de-classes.md` | `lib/modelos/hortalica_catalogo.dart`, `lib/data/catalogo_hortalicas*.dart`, `lib/diagnostico_saude.dart`, `assets/conteudo_guia/*.json` | `CT07`, `CT09`, `CT11`, `CT15` | **Implementado** |
| **RNF01–RNF03** | Desempenho (ISO 25010) | `04-diagrama-de-sequencia.md` | `lib/data/catalogo_api_service.dart`, `lib/data/conteudo_guia.dart`, `lib/pages/scanner_page.dart` | `CT08`, `CT09`, `CT24` | **Implementado** (SLA carga em produção) |
| **RNF04–RNF06** | Segurança (ISO 25010) | Arquitetura / LGPD | `lib/services/*.dart`, `lib/data/catalogo_api_service.dart`, `lib/main.dart`, `.gitignore`, `.env.example`, `lib/modelos_horta.dart` | `CT01`, `CT02`, `CT25` | **Implementado** |
| **RNF07–RNF09** | Usabilidade (ISO 25010) | `06-diagrama-de-componentes-codigo.md` | `lib/main.dart`, `lib/app/horta_app.dart`, `lib/pages/*.dart`, `lib/widgets/*.dart` | `CT10` a `CT23`, `CT26` | **Implementado** |
| **RNF10–RNF12** | Confiabilidade (ISO 25010) | `04-diagrama-de-sequencia.md`, `05-diagrama-de-estados.md` | `lib/controllers/catalogo_controller.dart`, `lib/widgets/catalog_image.dart`, `lib/pages/scanner_page.dart`, `lib/main.dart` | `CT07`, `CT21`, `CT22`, `CT24` | **Implementado** (`RNF11` futuro) |
| **RNF13–RNF16** | Manutenibilidade e Portabilidade (ISO 25010) | `06-diagrama-de-componentes-codigo.md`, `README.md` | Estrutura `lib/`, `analysis_options.yaml`, `pubspec.yaml`, alvos `android/`, `windows/`, `web/` | `flutter analyze` (0 issues) + `flutter test` (23/23 aprovados) | **Implementado** |

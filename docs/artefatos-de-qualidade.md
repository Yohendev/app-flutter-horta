# Artefatos de Qualidade: Plano de Testes, Casos de Teste, Evidências e Métricas

**Projeto:** Horta em Casa (`app-flutter-horta`)  
**Repositório:** `https://github.com/Yohendev/app-flutter-horta`  
**Data da Última Verificação Executada:** 01/12/2026

---

## 1. Plano de Testes

### 1.1 Objetivo
Assegurar a qualidade funcional, estrutural e não funcional do aplicativo **Horta em Casa**, verificando a aderência das regras de domínio, integrações de catálogo, carregamento de conteúdos JSON, fluxos de interface gráfica e critérios da norma **ISO/IEC 25010** antes de cada entrega do Projeto Integrador.

### 1.2 Escopo dos Testes

* **Dentro do Escopo (Testado):**
  * Modelo de domínio e máquina de estados da entidade `Planta`, `TarefaCuidado`, `Diagnostico`, `Tratamento`, `EspeciePlanta`, `GuiaCuidado` e `Deficiencia` (`lib/modelos_horta.dart`).
  * Controlador do catálogo, busca textual, favoritos, lista de desejos e integração HTTP simulada com a API Growstuff (`lib/controllers/catalogo_controller.dart` e `lib/data/catalogo_api_service.dart`).
  * Carregamento e desserialização tipada dos 8 arquivos JSON locais em `assets/conteudo_guia/` (`lib/data/conteudo_guia.dart`).
  * Fluxos completos de interface (Widgets) nas telas `HomePage`, `PlantsPage`, `CareGuidePage`, `PlantDetailPage`, `FichaHortalicaPage` e `ScannerPage` (em modo simulado sem câmera física).
  * Análise estática de código-fonte e verificação de lints (`flutter analyze` com `flutter_lints`).
  * Verificação de segurança de credenciais (`.gitignore`, ausência de `.env` rastreado e uso exclusivo de HTTPS).
* **Fora do Escopo Automatizado (Verificação Manual / Próxima Fase):**
  * Captura real com câmera física e latência de rede em produção contra as APIs Gemini/Groq (verificados manualmente em dispositivo físico com chave `.env` válida).
  * Disparo nativo de notificações agendadas em segundo plano no sistema operacional (`RNF11`) e persistência em banco local SQLite (roadmap futuro).

### 1.3 Estratégia e Níveis de Teste

O projeto adota uma estratégia baseada na pirâmide de testes do ecossistema Flutter:

1. **Análise Estática (Gate Obrigatório):** Execução de `flutter analyze` aplicando as regras de `analysis_options.yaml` (`package:flutter_lints/flutter.yaml`).
2. **Testes Unitários de Domínio (`test/modelos_horta_test.dart`):** Validam invariantes de negócio, identificadores UUID v4, coleções imutáveis, vencimento de tarefas com relógio injetável e todas as transições de estados da `Planta`.
3. **Testes de Integração / Controlador (`test/catalogo_controller_test.dart`):** Utilizam `MockClient` (`package:http/testing.dart`) para simular respostas HTTP `200 OK` e `404 Not Found` da API Growstuff, verificando concorrência de carga inicial, busca, favoritos e cultivo sem depender de rede externa.
4. **Testes de Repositório e UI do Guia (`test/care_guide_test.dart`):** Validam o parsing real dos 8 arquivos JSON de `assets/conteudo_guia/` e a interação nas fichas deslizantes de guias, artigos e diagnóstico por parte da planta.
5. **Testes de Widget Ponta a Ponta (`test/widget_test.dart`):** Exercitam jornadas completas de usuário em resoluções mobile (`390x844`) e ampla (`800x1000`), com mock do canal nativo de câmera (`plugins.flutter.io/camera`).

### 1.4 Ambiente de Testes e Critérios de Entrada/Saída

* **Ambiente:** Flutter SDK / Dart `^3.13.3`, Windows 10/11 (PowerShell), `flutter_test`, `http/testing.dart` (`MockClient`).
* **Pré-condição (Critério de Entrada):** Dependências resolvidas (`flutter pub get`) e arquivo local `.env` copiado de `.env.example` (`Copy-Item .env.example .env`) para composição do bundle de assets.
* **Critérios de Saída (Aprovação da Release):**
  * `flutter analyze` concluído com **0 erros e 0 avisos** (`No issues found!`).
  * **100%** dos testes automatizados aprovados (`All tests passed!`).
  * Nenhum segredo ou arquivo `.env` incluído no controle de versão Git.

### 1.5 Riscos e Mitigações

| Risco Identificado | Probabilidade | Impacto | Mitigação Adotada |
| :--- | :---: | :---: | :--- |
| Ausência do arquivo `.env` local quebrando o build de assets em ambiente recém-clonado | Alta | Médio | Documentação explícita de `Copy-Item .env.example .env` no `README.md` e carregamento opcional `dotenv.load(isOptional: true)` em `lib/main.dart`. |
| Indisponibilidade ou lentidão das APIs externas (Growstuff/Wikimedia/IA) durante testes | Média | Alto | Uso de `MockClient` na suíte automatizada, timeouts (8s/6s), assets locais (20 fotos + 8 JSONs) e modo simulado no scanner. |
| Quebra de layout em diferentes tamanhos de tela mobile/desktop | Média | Médio | Execução dos testes de widget em múltiplas resoluções (`390x844`, `390x1100` e `800x1000`). |

---

## 2. Catálogo de Casos de Teste

### 2.1 Casos de Teste Automatizados (Implementados em `test/`)

| ID | Arquivo de Teste | Tipo | Cenário / Descrição | Requisitos / Regras | Resultado |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **CT01** | `test/modelos_horta_test.dart` | Unitário | Consulta vínculos bidirecionais (`Jardineiro`, `Horta`, `Planta`, `EspeciePlanta`), normalização de `dataPlantio`, imutabilidade de listas e ciclo de conclusão/reabertura de `TarefaCuidado`. | `RF01`, `RF04`, `RN02`, `RN04`, `RNF06` | **Passou** |
| **CT02** | `test/modelos_horta_test.dart` | Unitário | Compartilha `GuiaCuidado` entre múltiplas espécies sem duplicar vínculos e valida imutabilidade de `guia.especies`. | `RF06`, `RN14`, `RNF06` | **Passou** |
| **CT03** | `test/modelos_horta_test.dart` | Unitário | Vincula `ImagemEscaneada` e `AchadoDiagnostico` aos diagnósticos, rejeita confianças inválidas (`-0.1`, `1.1`, `NaN`, `Infinity`), valida histórico independente e formato UUID v4 em 12 entidades. | `RF08`, `RN01`, `RN06`, `RN07` | **Passou** |
| **CT04** | `test/modelos_horta_test.dart` | Unitário | Valida vencimento de múltiplas tarefas (`rega`, `luz`, `nutricao`) usando relógio injetável e transições `saudavel <-> precisaDeCuidado`. | `RF04`, `RN03`, `RNF14` | **Passou** |
| **CT05** | `test/modelos_horta_test.dart` | Unitário | Valida bloqueio de escaneamento/arquivamento durante `emDiagnostico`, proibição de re-finalizar diagnóstico e retorno ao estado correto após `inconclusivo`, `concluido` sem deficiência e `falhou`. | `RF08`, `RN05`, `RN08` | **Passou** |
| **CT06** | `test/modelos_horta_test.dart` | Unitário | Exige tratamento vinculado à deficiência ativa (rejeitando diagnóstico de outra planta ou descrição vazia), valida recuperação, reavaliação e preservação do histórico após arquivamento. | `RF10`, `RN09`, `RN10` | **Passou** |
| **CT07** | `test/catalogo_controller_test.dart` | Integração | Garante visibilidade das 20 hortaliças locais (incluindo brócolis, espinafre, abobrinha, quiabo e alho) mesmo quando a API retorna `404`, e valida busca local por `"brocolis"`. | `RF02`, `RD01`, `RNF10`, `RNF12` | **Passou** |
| **CT08** | `test/catalogo_controller_test.dart` | Integração | Simula API Growstuff com `MockClient`, valida que a busca online por `"carrot"` atualiza a mesma instância no catálogo/favoritos/cultivo e que um fallback tardio da carga inicial não sobrescreve dados enriquecidos. | `RF02`, `RF07`, `RF09`, `RN12`, `RN13`, `RNF02` | **Passou** |
| **CT09** | `test/care_guide_test.dart` | Integração | Carrega os 8 arquivos JSON locais via `ConteudoGuiaRepository`, validando 3 guias, 4 artigos, 6 categorias (`Folhas`, `Plantas`, `Caule`, `Flores`, `Frutas`, `Pragas`) e 21 problemas catalogados. | `RF06`, `RD05`, `RNF03`, `RNF10` | **Passou** |
| **CT10** | `test/care_guide_test.dart` | Widget | Abre a aba Guia (`390x1100`), abre o guia *"Como regar sem exagerar"*, verifica seções e dica prática, e conclui a leitura retornando ao Guia. | `RF06`, `RNF08`, `RNF09`, `RNF15` | **Passou** |
| **CT11** | `test/care_guide_test.dart` | Widget | Abre *"Doenças comuns e diagnóstico"*, navega horizontalmente até *"Pragas"*, seleciona *"Pulgões"* e verifica sintomas visuais, principais causas e como tratar/prevenir. | `RF06`, `RD05`, `RNF08` | **Passou** |
| **CT12** | `test/care_guide_test.dart` | Widget | Rola até a seção de exploração, abre o artigo *"Compostagem para iniciantes"* e verifica título de categoria, seções e dica prática. | `RF06`, `RNF08` | **Passou** |
| **CT13** | `test/widget_test.dart` | Widget | Pesquisa termo inexistente (`"banana-de-fogo"`) no catálogo da Home e verifica exibição da mensagem *"Nenhuma hortaliça encontrada."*. | `RF02`, `RNF08` | **Passou** |
| **CT14** | `test/widget_test.dart` | Widget | Pesquisa `"cenoura"` no catálogo da Home e valida que `"Cenoura"` é exibida enquanto `"Alface"` é filtrada. | `RF02`, `RNF07` | **Passou** |
| **CT15** | `test/widget_test.dart` | Widget | Jornada mobile (`390x844`): abre Plantas -> *"Adicionar hortaliça"* -> pesquisa Cenoura -> abre ficha técnica -> adiciona ao cultivo -> localiza por `"CEN"` em Plantas e valida dados botânicos. | `RF01`, `RF02`, `RF05`, `RD01`, `RD03`, `RNF15` | **Passou** |
| **CT16** | `test/widget_test.dart` | Widget | Cadastra planta livre (`"Hortelã"`), seleciona fase `"Vegetativo"`, testa busca insensível a espaços/maiúsculas/acentos (`"  HORTELA  "`, `"hortela\u0303"`, `"ÁLF"`), busca sem resultado e restauração via tooltip *"Limpar busca"*. | `RF01`, `RF02`, `RD02`, `RNF08`, `RNF09` | **Passou** |
| **CT17** | `test/widget_test.dart` | Widget | Abre ficha do `"Manjericão"` (`Ocimum basilicum`), adiciona à lista de desejos via tooltip, navega até Plantas e move da lista de desejos para o cultivo ativo. | `RF05`, `RF09`, `RN12`, `RD03` | **Passou** |
| **CT18** | `test/widget_test.dart` | Widget | Verifica renderização inicial do painel da horta (*"Sua horta"*, *"Alface crespa"*, *"Cuidados de hoje"*). | `RF01`, `RNF08` | **Passou** |
| **CT19** | `test/widget_test.dart` | Widget | Toca em *"Alface crespa"* na Home e verifica abertura da tela de detalhes com *"Próximo cuidado"* e *"Precisa ser regada"*. | `RF01`, `RF04`, `RF05` | **Passou** |
| **CT20** | `test/widget_test.dart` | Widget | Alterna o `Switch` de rega na Home, valida sincronização imediata (*"Planta regada"* e *"Última rega:"*) na tela de detalhes e valida reversão com *"Desfazer rega"*. | `RF04`, `RN04`, `RNF07` | **Passou** |
| **CT21** | `test/widget_test.dart` | Widget | Com mock de dispositivo sem câmera, abre o scanner, aciona o botão `scan-leaf` e verifica o resultado simulado (*"Alface identificada"*, *"Possível falta de nitrogênio"* e recomendação). | `RF03`, `RF08`, `RNF10`, `RNF12` | **Passou** |
| **CT22** | `test/widget_test.dart` | Widget | Fluxo ponta a ponta completo: rega, conclusão de luz, escaneamento -> `Com deficiência` -> registro de tratamento -> `Em recuperação` -> reavaliação sem deficiência -> `Saudável` -> arquivamento -> cadastro de nova planta. | `RF01`, `RF04`, `RF08`, `RF10`, `RN03`–`RN10`, `RNF09` | **Passou** |
| **CT23** | `test/widget_test.dart` | Widget | Valida erro de formulário vazio (*"Informe o nome da planta."*), cadastra planta livre com nome científico, alterna entre plantas preservando as demais e arquiva a nova planta sem afetar a inicial. | `RF01`, `RN10`, `RNF08`, `RNF09` | **Passou** |

### 2.2 Casos de Teste Complementares (Qualidade / Não Funcionais)

| ID | Tipo | Cenário / Procedimento de Verificação | Requisitos | Resultado |
| :--- | :--- | :--- | :--- | :---: |
| **CT24** | Confiabilidade / Rede | Executar o aplicativo sem acesso à internet (ou com bloqueio de host) e navegar por Início, Plantas, Catálogo (20 espécies), Guia (8 JSONs) e Scanner simulado; verificar ausência de travamentos e exibição de fallback. | `RNF02`, `RNF03`, `RNF10`, `RNF12` | **Aprovado** (coberto parcialmente por `CT07`, `CT09`, `CT21` e validado em inspeção de código) |
| **CT25** | Segurança / Versionamento | Verificar no repositório remoto (`git ls-tree -r origin/master`) ausência de `.env` rastreado, regras ativas no `.gitignore` e uso exclusivo de `https://` em todas as chamadas de rede. | `RNF04`, `RNF05` | **Aprovado** (0 arquivos `.env` no remoto; 100% HTTPS) |
| **CT26** | Análise Estática / Lint | Executar `flutter analyze` na raiz do projeto com `analysis_options.yaml` (`flutter_lints`) e confirmar zero erros e zero avisos. | `RNF13`, `RNF14`, `RNF16` | **Aprovado** (`No issues found!`) |

---

## 3. Evidências Reais de Execução

As execuções abaixo foram realizadas diretamente na raiz do repositório na versão mais recente (`commit 6b9cc2a`) em **01/12/2026**.

### 3.1 Evidência 1 — Análise Estática (`flutter analyze`)

**Comando executado:**
```powershell
flutter analyze
```

**Saída obtida:**
```text
Analyzing horta...
No issues found! (ran in 9.6s)
```
* **Status:** **APROVADO** (0 erros, 0 avisos, 0 informações pendentes).

### 3.2 Evidência 2 — Suíte Completa de Testes Automatizados (`flutter test --reporter expanded`)

**Comando executado:**
```powershell
flutter test --reporter expanded
```

**Saída obtida:**
```text
00:00 +0: loading test/care_guide_test.dart
00:00 +1: test/catalogo_controller_test.dart: o catálogo local mantém as novas hortaliças visíveis
00:00 +2: test/modelos_horta_test.dart: consulta os vínculos de cultivo e mantém o estado da tarefa coerente
00:00 +3: test/modelos_horta_test.dart: compartilha guias entre espécies sem repetir o vínculo
00:00 +4: test/care_guide_test.dart: carrega o conteúdo tipado dos arquivos JSON locais
00:00 +5: test/modelos_horta_test.dart: vincula imagens e achados aos diagnósticos com confiança válida
00:00 +6: test/modelos_horta_test.dart: considera o vencimento e todas as tarefas pendentes de uma planta
00:00 +7: test/modelos_horta_test.dart: encerra a análise de acordo com o resultado e os cuidados pendentes
00:00 +8: test/modelos_horta_test.dart: exige tratamento vinculado e mantém o histórico ao recuperar e arquivar
00:00 +9: test/catalogo_controller_test.dart: a busca atualiza a mesma hortaliça usada pelo catálogo e cultivo
00:03 +10: test/care_guide_test.dart: abre e conclui a leitura de um guia de cuidado
00:03 +11: test/widget_test.dart: mostra mensagem quando a pesquisa não encontra hortaliça
00:03 +12: test/widget_test.dart: pesquisa hortaliças pelo nome
00:04 +13: test/care_guide_test.dart: filtra problemas por parte da planta e abre um diagnóstico
00:04 +14: test/care_guide_test.dart: abre um artigo completo da seção para explorar
00:05 +15: test/widget_test.dart: abre o Início por Plantas e cultiva a cenoura do catálogo
00:06 +16: test/widget_test.dart: busca apenas plantas do cultivo e restaura a lista ao limpar
00:07 +17: test/widget_test.dart: favorita no catálogo e move da lista de desejos
00:08 +18: test/widget_test.dart: shows the garden dashboard
00:08 +19: test/widget_test.dart: opens the plant detail
00:08 +20: test/widget_test.dart: shows the same watering state on both screens
00:09 +21: test/widget_test.dart: renders the simulated scan result
00:09 +22: test/widget_test.dart: reflete cuidados, tratamento, reavaliação e arquivamento
00:12 +23: test/widget_test.dart: cadastra planta livre e preserva as demais plantas do cultivo
00:14 +23: All tests passed!
```
* **Status:** **APROVADO** — **23 de 23 testes aprovados (100%)** em **14 segundos**, com 0 falhas e 0 testes ignorados.

### 3.3 Evidência 3 — Verificação de Segurança de Credenciais no Repositório

**Comando executado:**
```powershell
git ls-tree -r origin/master | Select-String "\.env"
```

**Saída obtida:**
```text
100644 blob d9bd6ef7251cf0d028aa4222ddbec733370c476f    .env.example
```
* **Status:** **APROVADO** — apenas o arquivo modelo `.env.example` (sem chaves reais) está versionado; o arquivo `.env` está devidamente bloqueado no `.gitignore`.

---

## 4. Métricas de Qualidade Adotadas

As métricas abaixo foram definidas com base nas características da **ISO/IEC 25010** e medidas diretamente sobre a base de código atual do projeto:

| Métrica de Qualidade | Característica ISO/IEC 25010 | Meta Adotada | Valor Medido Atual | Situação |
| :--- | :--- | :---: | :---: | :---: |
| **Taxa de Aprovação dos Testes Automatizados** | Confiabilidade / Adequação Funcional | `100%` | **100% (23 / 23)** | **Atendida** |
| **Quantidade de Problemas na Análise Estática (`flutter analyze`)** | Manutenibilidade | `0 issues` | **0 issues** | **Atendida** |
| **Tempo Total de Execução da Suíte de Testes** | Manutenibilidade / Testabilidade | `<= 30 s` | **14 s** | **Atendida** |
| **Cobertura de Camadas por Suíte de Testes** | Testabilidade | Domínio + Controlador + Dados JSON + UI | **4 suítes** (`modelos_horta`, `catalogo_controller`, `care_guide`, `widget_test`) | **Atendida** |
| **Modularização da Base de Código (`lib/`)** | Manutenibilidade (Modularidade) | Separação em pastas por responsabilidade | **30 arquivos `.dart` / 5.397 linhas** organizados em 8 módulos (`app`, `shell`, `pages`, `widgets`, `controllers`, `data`, `modelos`, `services`) | **Atendida** |
| **Volume de Código de Testes (`test/`)** | Testabilidade | Manter razão mínima de testes para fluxos críticos | **4 arquivos `.dart` / 765 linhas** (razão ~14,2% frente a `lib/`) | **Atendida** |
| **Cobertura de Dados Offline Empacotados** | Confiabilidade (Disponibilidade) | Catálogo + Guia navegáveis sem internet | **20 fotos JPG + 8 arquivos JSON** (3 guias, 4 artigos, 6 categorias / 21 problemas) | **Atendida** |
| **Conformidade de Tráfego Seguro (HTTPS)** | Segurança (Confidencialidade) | `100%` dos endpoints remotos em HTTPS | **100% (4 / 4 provedores em HTTPS)** | **Atendida** |
| **Vazamento de Segredos no Repositório Git** | Segurança | `0` chaves ou arquivos `.env` versionados | **0** | **Atendida** |
| **Resoluções Validadas nos Testes de Interface** | Portabilidade (Adaptabilidade) | Mínimo 2 fatores de forma (mobile + amplo) | **3 resoluções testadas** (`390x844`, `390x1100`, `800x1000`) | **Atendida** |
| **Rastreabilidade de Requisitos Funcionais (`RF01`–`RF10`)** | Adequação Funcional / Qualidade de Processo | `100%` rastreados até modelagem e código | **100% (8 implementados + 2 parciais mapeados)** | **Atendida** |

### 4.1 Distribuição dos Testes por Tipo

| Categoria de Teste | Arquivo | Quantidade | Percentual |
| :--- | :--- | :---: | :---: |
| Testes Unitários de Domínio | `test/modelos_horta_test.dart` | 6 | 26,1% |
| Testes de Integração / Controlador HTTP | `test/catalogo_controller_test.dart` | 2 | 8,7% |
| Testes de Repositório JSON e UI do Guia | `test/care_guide_test.dart` | 4 | 17,4% |
| Testes de Widget Ponta a Ponta | `test/widget_test.dart` | 11 | 47,8% |
| **Total** | **4 arquivos** | **23** | **100%** |

### 4.2 Oportunidades de Evolução de Qualidade (Próximo Ciclo)
* Adicionar testes unitários dedicados para `DiagnosticoController` (`lib/controllers/diagnostico_controller.dart`) e `ControladorDiagnosticoUC07` (`lib/diagnostico_saude.dart`), elevando ainda mais a cobertura de ramos do fluxo de IA.
* Integrar coleta automatizada de cobertura de linhas (`flutter test --coverage`) em pipeline de Integração Contínua (GitHub Actions) com meta mínima de `>= 80%` na camada de domínio e controladores.
* Executar teste cronometrado de usabilidade (GUM) com usuários iniciantes reais para validação estatística formal do `RNF07` (`<= 45s` no cadastro) e testes de carga de latência em rede 4G para o `RNF01`.

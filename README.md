# Horta

Aplicativo Flutter desenvolvido para auxiliar pessoas no cuidado de hortas domésticas. O projeto permite acompanhar plantas, organizar tarefas de cultivo, consultar orientações e simular o diagnóstico da saúde das folhas.

Este projeto faz parte de um Projeto Integrador e reúne interface mobile, modelagem UML, regras de domínio e testes automatizados.

## Principais funcionalidades

- Visualizar o painel da horta.
- Cadastrar e acompanhar plantas.
- Registrar a conclusão de cuidados de rega e luz.
- Consultar detalhes, histórico de estado e informações da planta.
- Acompanhar uma lista de plantas desejadas.
- Explorar um catálogo local de 20 hortaliças, com filtros por ambiente de cultivo e categoria.
- Visualizar fotos locais das hortaliças, com enriquecimento de dados e imagens online quando disponível.
- Favoritar espécies e enviar ou atualizar itens na lista de desejos.
- Abrir fichas completas com luminosidade, temperatura, colheita e dicas de solo.
- Mover hortaliças da lista de desejos para o cultivo.
- Preparar a fase de crescimento das plantas do catálogo.
- Pesquisar hortaliças pelo nome no catálogo local e em resultados online restritos a espécies cultiváveis.
- Utilizar a API Growstuff para complementar dados e fotos de cultivo; imagens online também podem vir da Wikimedia.
- Informar claramente quando a planta precisa de rega ou já foi regada.
- Exibir uma mensagem clara quando uma pesquisa não encontra hortaliças.
- Ler guias e artigos em páginas deslizantes e consultar dicas práticas de cultivo.
- Diagnosticar problemas por folhas, planta, caule, flores, frutos e pragas, com orientações de tratamento e prevenção.
- Simular o escaneamento de uma folha e o diagnóstico de possíveis deficiências.
- Registrar tratamentos e reavaliar plantas em recuperação.
- Arquivar plantas que não fazem mais parte do cultivo ativo.

## Status do projeto

As telas, navegação, estados das plantas e o fluxo demonstrativo de diagnóstico estão implementados.

Recursos que ainda são simulações ou estão preparados para integração futura:

- Câmera física.
- Serviço externo de inteligência artificial.
- Persistência em banco de dados.
- Notificações locais.
- Sincronização em nuvem.
- Enquanto o aplicativo estiver aberto, os dados são mantidos em memória.

## Tecnologias utilizadas

- Flutter
- Dart
- Material 3
- Testes de widget com `flutter_test`
- `camera` e `image_picker` como dependências preparadas para recursos de câmera
- PlantUML, usado nos diagramas de documentação

## Interface

O aplicativo possui uma identidade visual botânica própria:

- Verde sálvia: `#97BA7F`
- Amarelo suave: `#FFE04E`
- Coral: `#F9998D`
- Pêssego: `#F6A882`
- Texto principal: `#23352B`
- Fundo: `#F8F8F3`

As principais áreas são:

1. **Início** — saudação, situação da horta e cuidados do dia.
2. **Plantas** — cadastro, busca visual e acompanhamento das plantas.
3. **Guia** — artigos interativos sobre cuidados, cultivo e diagnóstico botânico.
4. **Perfil** — informações do jardineiro e dados do cultivo.
5. **Detalhes da planta** — estado de saúde, cuidados e informações específicas.
6. **Scanner** — simulação do diagnóstico por imagem.

## Estrutura do projeto

```text
lib/
├── main.dart                  # Inicialização e composição das partes do aplicativo
├── app/                       # Widget raiz e tema
├── controllers/               # Estado do catálogo e fluxo de diagnóstico
├── data/                      # Catálogos e repositório de conteúdo local
├── modelos/                   # Modelos tipados do catálogo e dos artigos
├── pages/                     # Telas do aplicativo
├── services/                  # Integrações de análise e modelos de resposta
├── shell/                     # Navegação principal e barra inferior
└── widgets/                   # Componentes reutilizáveis e fichas deslizantes

assets/
├── hortalicas/                # Fotos locais do catálogo
└── conteudo_guia/             # Guias, artigos e categorias de diagnóstico em JSON

test/                          # Testes de widget e de comportamento
```

Cada camada tem uma responsabilidade principal:

- `app` configura o aplicativo e o tema global.
- `shell` gerencia a navegação e a orquestração entre abas.
- `pages` contém as telas do aplicativo.
- `widgets` reúne componentes reutilizáveis, incluindo os leitores de artigos e o explorador de diagnóstico.
- `controllers` gerencia o estado reativo da aplicação.
- `data` reúne o catálogo local, os dados complementares e o repositório de conteúdo.
- `modelos` contém os modelos tipados das hortaliças e do conteúdo do Guia.
- `modelos_horta.dart` concentra o modelo de domínio do cultivo.
- `diagnostico_saude.dart` concentra a lógica de diagnóstico.
- `test` verifica o comportamento das regras e dos widgets.
- `services` encapsula integrações com serviços externos (como APIs de IA) e os modelos de dados de resposta.

### Catálogo e conteúdo do Guia

O catálogo mantém os dados de 20 hortaliças em arquivos separados: o agregador `lib/data/catalogo_hortalicas.dart` combina as listas iniciais e complementares, preservando a ordem usada pela aplicação. As fotos JPG correspondentes ficam em `assets/hortalicas/`; quando há conexão, o serviço pode complementar os dados e usar fotos do Growstuff ou da Wikimedia.

Os guias, quatro artigos de exploração e seis categorias de diagnóstico ficam em arquivos JSON separados dentro de `assets/conteudo_guia/`. O aplicativo carrega esse conteúdo localmente, sem depender de uma API para abrir o Guia. Esses arquivos são incluídos no aplicativo e podem ser inspecionados; JSON local organiza os dados, mas não os protege nem os oculta.

## Como executar

### Pré-requisitos

- Flutter instalado e configurado.
- Google Chrome para execução no navegador.
- Android Studio e SDK Android para executar no Android.
- Visual Studio com **Desktop development with C++** para executar no Windows.

### Instalação

Na pasta do projeto, execute:

```powershell
Copy-Item .env.example .env
# Edite .env e substitua o valor de GEMINI_API_KEY pela sua chave do Google AI Studio.
flutter pub get
flutter run -d chrome
```

O `.env` é opcional para abrir o aplicativo, mas necessário para o diagnóstico via Gemini. Ele é ignorado pelo Git; não compartilhe nem versione sua chave. Como o Flutter inclui assets no aplicativo compilado, uma chave armazenada no cliente pode ser extraída. Para produção, use um backend para intermediar chamadas à IA.

Para Windows Desktop:

```powershell
flutter run -d windows
```

Para Android:

```powershell
flutter run
```

Também é possível escolher o dispositivo exibido por:

```powershell
flutter devices
```

## Testes

Execute todos os testes automatizados:

```powershell
flutter test
```

Verifique problemas de análise estática:

```powershell
flutter analyze
```

Os testes cobrem regras de cultivo, catálogo, carregamento do conteúdo JSON, leitura de guias e artigos, diagnóstico por sintomas, cadastro de plantas, cuidados, tratamentos, reavaliação e navegação entre telas.

## Arquitetura e modelagem

O projeto utiliza uma organização em camadas de forma simples:

- **Apresentação:** widgets e telas Flutter.
- **Aplicação:** navegação e ações disponíveis ao usuário.
- **Domínio:** jardineiro, horta, planta, tarefa, diagnóstico e espécies.
- **Infraestrutura futura:** câmera, banco de dados, notificações e inteligência artificial.

A documentação técnica está disponível em:

- [Relatório do Projeto Integrador](RELATORIO_PROJETO_INTEGRADOR.md)
- [Documentação dos diagramas](docs/README.md)
- [Casos de uso](Diagramas/01-casos-de-uso.md)
- [Caso de uso crítico de diagnóstico](Diagramas/02-caso-de-uso-critico.md)
- [Diagrama de classes](Diagramas/03-diagrama-de-classes.md)
- [Diagrama de sequência](Diagramas/04-diagrama-de-sequencia.md)
- [Diagrama de estados](Diagramas/05-diagrama-de-estados.md)
- [Estrutura de componentes do código](Diagramas/06-diagrama-de-componentes-codigo.md)

## Equipe

- Isa Clara Siqueira de Oliveira Silva Bispo
- João Vitor de Lima Barbosa
- Ana Beatriz Duarte Pinheiro
- João Vitor de Santana Silva

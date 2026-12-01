# Relatório Técnico: Arquitetura TCP/IP e Protocolos no Projeto Integrador (PI)

---

## 1. Identificação do Projeto e da Equipe

* **Nome do Projeto (PI):** Horta em Casa — Aplicativo Móvel de Manejo, Guia Botânico e Diagnóstico Inteligente de Cultivo Doméstico
* **Turma / Período:** [Preencher com sua Turma / Ex: Ciência da Computação / Engenharia de Software]
* **Repositório do Projeto:** [github.com/Yohendev/app-flutter-horta](https://github.com/Yohendev/app-flutter-horta)
* **Ambiente de Testes e Execução:** Flutter SDK / Dart `^3.13.3`, Android Studio, dispositivos Android físicos/emuladores, Windows Desktop e navegador Chrome.

### Breve Descrição da Aplicação e Fluxo de Dados na Rede
O aplicativo **Horta em Casa** é uma solução multiplataforma desenvolvida em Flutter voltada ao acompanhamento de hortas domésticas, reunindo painel de cuidados (rega e luz), catálogo de 20 hortaliças com busca, guia interativo de artigos e diagnóstico fitossanitário visual.

> [!NOTE] Arquitetura Adotada: Mobile-to-Cloud (API-First) com Estratégia Híbrida (Offline-First)
> A aplicação adota o padrão **Mobile-to-Cloud (API-First)**, sem a necessidade de um servidor de backend intermediário mantido pela equipe, combinado com recursos locais (*offline-first*) para conteúdo estático:
> * **Conteúdo Estático Local (sem consumo de rede):** 20 fotos locais em `assets/hortalicas/` e 8 arquivos JSON em `assets/conteudo_guia/` (guias, artigos e 6 categorias de diagnóstico carregados por `lib/data/conteudo_guia.dart`), garantindo abertura instantânea do Guia e economia de banda móvel.
> * **Serviços Remotos na Nuvem (pilha TCP/IP completa):**
>   1. **Catálogo Agronômico Público:** API REST da plataforma *Growstuff* (`www.growstuff.org`) para enriquecimento de dados botânicos e fotografias de cultivo.
>   2. **Contingência de Imagens:** API pública da *Wikimedia Commons* (`commons.wikimedia.org/w/api.php`) quando não há imagem disponível no Growstuff, além de download direto de mídia via `Image.network` em `lib/widgets/catalog_image.dart`.
>   3. **Diagnóstico Fitossanitário por IA:** APIs de visão computacional da *Google* (`generativelanguage.googleapis.com`) e da *Groq* (`api.groq.com`) para análise visual das folhas fotografadas.

Quando o aplicativo inicia, consulta uma hortaliça ou envia uma fotografia da câmera para o diagnóstico visual, os dados (parâmetros de busca ou imagem JPEG codificada em Base64) são encapsulados pelo cliente Flutter em requisições **HTTPS** criptografadas. Esses pacotes trafegam pela rede local sem fio (Wi-Fi) ou rede móvel, são roteados pela Internet até os datacenters dos provedores das APIs e retornam como payloads **JSON** estruturados que atualizam reativamente a interface do usuário.

---

## 2. Protocolo da Aplicação e Camada de Aplicação

### 2.1 Protocolo Utilizado e Operação na Comunicação
O protocolo principal da camada de aplicação no projeto é o **HTTPS (Hypertext Transfer Protocol Secure)**, operando sobre **TLS 1.2 / TLS 1.3** na porta padrão **443 TCP**, estruturado no estilo arquitetural **REST (Representational State Transfer)** com serialização em **JSON (JavaScript Object Notation)**. Em apoio à resolução de nomes de domínio, opera o protocolo **DNS (Domain Name System)** na porta **53 UDP/TCP**.

A comunicação segue o modelo cliente-servidor fim-a-fim:
1. **Resolução de Nomes (DNS):** Antes de abrir a conexão, o sistema operacional traduz os domínios (`www.growstuff.org`, `commons.wikimedia.org`, `generativelanguage.googleapis.com` e `api.groq.com`) em endereços IP roteáveis.
2. **Estabelecimento de Canal Seguro (TLS):** O cliente HTTP do Flutter negocia o aperto de mão (*handshake*) TLS, validando o certificado digital do servidor e acordando chaves simétricas de sessão para cifrar toda a troca de dados.
3. **Ciclo de Requisição e Resposta HTTP:**
   * **Método `GET` (Catálogo Agronômico e Fotos):**
     * Em `lib/data/catalogo_api_service.dart`, o app requisita `https://www.growstuff.org/crops/$slug.json` para obter descrição, maturação, luminosidade, espaçamento, germinação, meses de semeadura e nome científico (mapeando 20 espécies em português para slugs em inglês).
     * Em seguida, realiza `GET` em `/crops/$slug/photos.json`; caso não encontre imagem, consulta `https://commons.wikimedia.org/w/api.php`.
   * **Método `POST` (Diagnóstico Visual por IA):**
     * Em `lib/services/gemini_plant_service.dart`, a foto capturada é convertida em Base64 e enviada em um corpo JSON com `systemInstruction` definindo regras estritas de classificação (`doente`, `saudavel`, `nao_e_planta`, `desconhecida`).
     * Em `lib/services/groq_plant_service.dart`, existe uma integração alternativa equivalente utilizando o cabeçalho `Authorization: Bearer` e o formato `data:image/jpeg;base64,...`.
   * **Códigos de Status HTTP:** Respostas `200 OK` têm seus bytes decodificados em UTF-8 (`utf8.decode` + `jsonDecode`) e convertidos em modelos tipados (`lib/services/resultado_analise.dart`), enquanto códigos de falha (`4xx`/`5xx`) ou exceções de rede acionam tratamentos seguros e mensagens claras na interface.

### 2.2 Função da Camada de Aplicação no Modelo TCP/IP
A camada de aplicação ocupa o nível mais alto da pilha TCP/IP e conecta diretamente a lógica do software Flutter aos serviços de comunicação de rede. Cabe a essa camada:
* Definir métodos, rotas (URIs), semântica das mensagens e códigos de status HTTP.
* Negociar formatos de representação de mídia via cabeçalhos MIME (`Content-Type: application/json`, `image/jpeg`).
* Transportar credenciais de acesso nos cabeçalhos HTTP (`x-goog-api-key`, `Authorization: Bearer`), carregadas na inicialização do app via `dotenv.load` em `lib/main.dart`.
* Serializar e desserializar objetos de domínio Dart (`HortalicaCatalogo` e `ResultadoAnalise`) em documentos JSON codificados em UTF-8.

### 2.3 Motivo da Escolha no Projeto Integrador
1. **Arquitetura Mobile-to-Cloud sem Backend Intermediário:** No escopo acadêmico do PI, o consumo direto de APIs REST consolidadas elimina o custo e a complexidade de hospedar um servidor dedicado, reduz um salto de rede intermediário e permite focar na experiência mobile enquanto exercita integralmente o modelo cliente-servidor TCP/IP. *(Em evolução futura para ambiente de produção, conforme documentado no `README.md`, recomenda-se introduzir um backend intermediário para isolar totalmente as chaves de IA do pacote cliente).*
2. **Interoperabilidade Universal:** REST sobre HTTPS/JSON é suportado nativamente pelo pacote oficial `http: ^1.6.0` (`pubspec.yaml`) em todas as plataformas alvo do Flutter (Android, Windows e Web).
3. **Confidencialidade e Integridade em Trânsito:** O uso obrigatório de HTTPS impede interceptação (*sniffing*) ou adulteração (*man-in-the-middle*) das imagens enviadas, das respostas botânicas e das chaves de autenticação trafegadas nos cabeçalhos.
4. **Leveza e Hibridismo Offline-First:** Combinar JSON leve nas APIs com assets locais (`assets/hortalicas/` e `assets/conteudo_guia/`) minimiza o consumo de dados móveis e garante resiliência quando o usuário está sem conectividade.

---

## 3. Análise Completa por Camadas do Modelo TCP/IP

```text
+----------------------------------------------------------------------------+
|                        MODELO TCP/IP DE 5 CAMADAS                          |
|                            NO APP HORTA EM CASA                            |
+============================================================================+
| 5. APLICAÇÃO   | HTTPS (Porta 443), REST, JSON, DNS (Porta 53 UDP/TCP)     |
|                | Growstuff, Wikimedia Commons e APIs de IA (Gemini / Groq) |
+----------------+-----------------------------------------------------------+
| 4. TRANSPORTE  | TCP (3-Way Handshake, Segmentação, Janela Deslizante)     |
|                | Entrega ordenada e confiável de fotos Base64 e JSON       |
+----------------+-----------------------------------------------------------+
| 3. REDE        | IPv4 / IPv6, Roteamento (BGP/OSPF), NAT, ICMP             |
| (INTERNET)     | Encaminhamento de datagramas entre celular e datacenters  |
+----------------+-----------------------------------------------------------+
| 2. ENLACE      | IEEE 802.11 (Wi-Fi) no celular / IEEE 802.3 (Ethernet)    |
|                | Endereçamento MAC, Quadros, ARP/NDP, CSMA/CA, CRC-32      |
+----------------+-----------------------------------------------------------+
| 1. FÍSICA      | Radiofrequência (2.4 GHz / 5 GHz), Fibra Óptica, UTP      |
|                | Modulação de sinais eletromagnéticos, ópticos e elétricos |
+----------------+-----------------------------------------------------------+
```

---

### 3.1 Camada de Aplicação
* **Protocolos e Portas:** HTTPS (TCP 443), DNS (UDP/TCP 53).
* **Função Técnica no PI:** Constrói as solicitações HTTP, define cabeçalhos de conteúdo e autenticação, e interpreta o JSON recebido dos servidores externos.
* **Implementação Real no Código:**
  * `_carregarCultivo` (`lib/data/catalogo_api_service.dart`): executa `GET` no Growstuff e, se necessário, recorre a `_buscarFotoWikimedia`.
  * `analisarPlanta` (`lib/services/gemini_plant_service.dart`): monta o `POST` com a fotografia da folha em Base64 e instruções de resposta estrita em JSON.
  * `DiagnosticoController.avaliarResultado` (`lib/controllers/diagnostico_controller.dart`): processa o JSON decodificado, confere correspondência com os artigos do app e controla até 3 tentativas antes de exibir aviso de doença não reconhecida.

---

### 3.2 Camada de Transporte
* **Protocolo Principal Utilizado:** **TCP (Transmission Control Protocol)** *(com UDP atuando nas consultas DNS rápidas)*.
* **Função Técnica no PI:** Assegura comunicação orientada a conexão, entrega confiável, controle de fluxo e ordenação exata de bytes entre o processo Flutter no smartphone e os processos servidores na porta 443.
* **Mecanismos e Justificativa:**
  * **Handshake Triplo (3-Way Handshake):** Antes de iniciar a negociação TLS e a troca HTTP, cliente e servidor sincronizam números de sequência via `SYN -> SYN-ACK -> ACK`.
  * **Segmentação e Retransmissão Confiável:** Fotografias codificadas em Base64 ultrapassam o tamanho máximo de um segmento (MSS) e são fragmentadas em múltiplos segmentos TCP. Caso haja perda de pacote no Wi-Fi, o TCP detecta a ausência de confirmação (`ACK`) e retransmite automaticamente apenas o trecho perdido.
  * **Controle de Fluxo e Congestionamento:** A Janela Deslizante (*Sliding Window*) regula a taxa de envio conforme a capacidade do receptor e as condições da rede.
  * **Por que TCP e não UDP?** Diferentemente de chamadas de voz ou streaming em tempo real (onde descartar um quadro atrasado é aceitável), o diagnóstico fitossanitário e os dados do catálogo exigem **integridade absoluta**. A perda de um único byte no Base64 da folha ou em uma chave JSON corromperia a imagem ou provocaria `FormatException` no `jsonDecode`.

---

### 3.3 Camada de Rede (Internet)
* **Protocolos Utilizados:** **IPv4 / IPv6**, roteamento interdomínio, **NAT (Network Address Translation)** e **ICMP**.
* **Função Técnica no PI:** Fornece endereçamento lógico universal e encaminhamento dos datagramas IP através de múltiplas redes intermediárias até o datacenter de destino.
* **Trajeto dos Pacotes no Cenário do App:**
  1. O smartphone ou computador recebe um IP privado na rede local via DHCP (ex.: `192.168.1.105/24`).
  2. Ao montar o datagrama destinado ao IP público do servidor (Growstuff, Wikimedia, Google ou Groq), o sistema identifica que o destino está fora da sub-rede local e encaminha o pacote ao *Gateway* padrão (roteador).
  3. O roteador aplica **NAT**, substituindo o IP privado e a porta efêmera local pelo IP público da conexão de banda larga.
  4. Roteadores da operadora e da Internet consultam tabelas de roteamento (OSPF/BGP), decrementam o campo **TTL (Time to Live)** a cada salto e entregam o pacote ao servidor de destino, realizando o caminho inverso na resposta.

---

### 3.4 Camada de Enlace de Dados (Data Link)
* **Tecnologias e Padrões:** **IEEE 802.11 (Wi-Fi)** entre o celular e o ponto de acesso, **IEEE 802.3 (Ethernet)** nos enlaces cabeados e datacenters, além de **ARP** (IPv4) / **NDP** (IPv6).
* **Função Técnica no PI:** Garante a entrega de quadros (*frames*) salto a salto dentro de cada segmento local e controla o acesso compartilhado ao meio físico.
* **Operação no Cenário do App:**
  * **Endereçamento MAC e ARP:** Cada datagrama IP é encapsulado em um quadro contendo o endereço MAC da placa de rede do dispositivo e o MAC do roteador (descoberto via requisição broadcast ARP quando ausente na tabela local).
  * **Prevenção de Colisões no Wi-Fi:** Em redes IEEE 802.11, o mecanismo **CSMA/CA** escuta o canal sem fio antes da transmissão para evitar colisões entre dispositivos conectados ao mesmo roteador.
  * **Verificação de Integridade Local:** O campo **FCS (Frame Check Sequence)** com cálculo **CRC-32** detecta bits corrompidos por ruído ou interferência eletromagnética no enlace local.

---

### 3.5 Camada Física
* **Meios Físicos e Sinais:**
  * **Trecho sem fio (Smartphone -> Roteador):** Ondas eletromagnéticas de **Radiofrequência (2.4 GHz e 5 GHz)** com modulação digital (QAM) e multiplexação OFDM/OFDMA.
  * **Trecho cabeado / backbone (Roteador -> Provedor -> Nuvem):** Pulsos de luz em **Fibra Óptica** e sinais elétricos em cabos de **Par Trançado (UTP Cat5e/Cat6)** com conectores RJ-45.
* **Importância Prática no Projeto:** Transforma os bits (0s e 1s) dos quadros em sinais físicos reais. Interferências ou sinal Wi-Fi fraco elevam a taxa de erro físico, provocando retransmissões na camada de enlace/transporte e aumentando o tempo de resposta da busca no catálogo e da análise da folha pela IA.

---

## 4. Evidência Técnica e Justificativa Prática

### 4.1 Diagrama de Comunicação Fim-a-Fim (Scanner + Catálogo)

```mermaid
sequenceDiagram
    autonumber
    actor Usuario as Usuário (App Horta)
    participant App as Cliente Flutter (Smartphone)
    participant WiFi as Roteador Wi-Fi (NAT)
    participant DNS as Servidor DNS
    participant Cloud as APIs Nuvem (Growstuff / Wikimedia / Gemini)

    Note over App,Cloud: Camadas Física (RF/Fibra), Enlace (802.11/Ethernet) e Rede (IP/NAT)
    App->>DNS: Consulta DNS UDP porta 53 (FQDN -> IP)
    DNS-->>App: Endereço IP do servidor de destino

    Note over App,Cloud: Camada de Transporte (TCP porta 443) + Segurança (TLS)
    App->>WiFi: TCP SYN
    WiFi->>Cloud: TCP SYN (NAT aplicado)
    Cloud-->>App: TCP SYN-ACK
    App->>Cloud: TCP ACK + Handshake TLS (Certificado X.509 + Chaves)
    Cloud-->>App: Canal Seguro HTTPS estabelecido

    Note over App,Cloud: Fluxo 1 — Enriquecimento do Catálogo (HTTPS GET)
    App->>Cloud: GET /crops/lettuce.json (timeout 8s)
    Cloud-->>App: 200 OK (JSON com dados agronômicos e URL de foto)

    Note over App,Cloud: Fluxo 2 — Diagnóstico Visual por IA (HTTPS POST)
    App->>Cloud: POST /v1beta/models/gemini-2.5-flash (Foto Base64 + Regras)
    Cloud-->>App: 200 OK (JSON: {"status": "doente", "doenca": "..."})

    Note over App: DiagnosticoController valida resposta e atualiza a tela
    App-->>Usuario: Exibe diagnóstico, alerta e orientações de manejo
```

---

### 4.2 Evidência de Código 1: Catálogo Agronômico com Timeout e Contingência de Imagens
Trecho real de `lib/data/catalogo_api_service.dart`:

```dart
Future<HortalicaCatalogo?> _carregarCultivo(HortalicaCatalogo item) async {
  final slug = _slugsIngles[item.id] ?? item.id;
  // Camada de Aplicação: requisição HTTPS GET com timeout de 8s
  final response = await _client
      .get(Uri.https('www.growstuff.org', '/crops/$slug.json'))
      .timeout(const Duration(seconds: 8));
  if (response.statusCode != 200) return null;

  final data = jsonDecode(response.body) as Map<String, dynamic>;
  // ... leitura dos atributos agronômicos ...

  String? foto;
  final photosResponse = await _client
      .get(Uri.https('www.growstuff.org', '/crops/$slug/photos.json'))
      .timeout(const Duration(seconds: 8));
  // ... contingência caso não haja foto no Growstuff ...
  foto ??= await _buscarFotoWikimedia(slug);
}
```

---

### 4.3 Evidência de Código 2: Envio de Imagem Base64 via HTTPS POST para IA
Trecho real de `lib/services/gemini_plant_service.dart`:

```dart
final bytes = await imagem.readAsBytes();
final base64Image = base64Encode(bytes);

final response = await http.post(
  Uri.parse(_endpoint),
  headers: {
    'Content-Type': 'application/json',
    'x-goog-api-key': apiKey,
  },
  body: jsonEncode({
    'systemInstruction': {
      'parts': [{
        'text': 'Você é um agrônomo especialista em hortas. Analise a imagem e responda apenas em JSON válido com as chaves "status" e "doenca"...'
      }]
    },
    'contents': [{
      'role': 'user',
      'parts': [
        {'text': 'Analise esta foto seguindo as regras.'},
        {
          'inlineData': {
            'mimeType': 'image/jpeg',
            'data': base64Image, // Payload binário codificado trafegado via TCP/TLS
          }
        }
      ]
    }],
    'generationConfig': {
      'temperature': 0.1,
      'responseMimeType': 'application/json',
    }
  }),
);
```

---

### 4.4 Diagrama do Encapsulamento na Pilha de Protocolos

```text
[Payload JSON: Dados da Hortaliça ou Foto Base64]    (5. Aplicação: HTTPS/JSON)
                       ↓
[Header TCP][Payload Cifrado via TLS]                (4. Transporte: Porta 443)
                       ↓
[Header IP][Header TCP][Payload TLS]                 (3. Rede: IPs Origem/Destino)
                       ↓
[Header 802.11/Ethernet][Pacote IP][CRC-32 FCS]      (2. Enlace: Endereços MAC)
                       ↓
010110010110010101101101011010010110111001101001     (1. Física: Ondas RF / Luz)
```

---

### 4.5 Impacto Prático das Escolhas de Rede no Projeto

1. **Desempenho e Economia de Banda:**
   * **Reutilização de conexões (`keep-alive`):** `lib/data/catalogo_api_service.dart` mantém uma única instância `http.Client _client` e um mapa de cache em memória (`_cache`), evitando novos handshakes TCP/TLS e consultas repetidas para o mesmo termo de busca.
   * **Limites de tempo (*timeouts*):** Requisições ao Growstuff expiram em 8 segundos e à Wikimedia em 6 segundos, impedindo travamento da interface em redes lentas.
   * **Assets locais para dados estáticos:** Manter 20 imagens em `assets/hortalicas/` e os 8 JSONs do Guia em `assets/conteudo_guia/` reduz drasticamente o número de requisições HTTP durante a navegação comum.
2. **Confiabilidade e Resiliência Offline:**
   * O uso de **TCP** garante integridade total na entrega de imagens Base64 e respostas JSON.
   * Caso a rede esteja indisponível, `lib/controllers/catalogo_controller.dart` mantém o catálogo local funcional com aviso claro ao usuário, `lib/widgets/catalog_image.dart` prioriza imagens locais (`assets/`) antes de recorrer a `Image.network`, e `lib/pages/scanner_page.dart` oferece contingência simulada quando a câmera não está disponível.
3. **Segurança e Boas Práticas:**
   * Todas as comunicações externas ocorrem exclusivamente sobre **HTTPS/TLS**, com carregamento opcional e isolado do `.env` via `flutter_dotenv` (`lib/main.dart`) e bloqueio no `.gitignore`.

---

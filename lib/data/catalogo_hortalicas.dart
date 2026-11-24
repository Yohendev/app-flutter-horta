enum AmbienteCultivo { indoor, externo }

enum NivelDificuldade { facil, medio, avancado }

enum FaseCrescimento { semeadura, vegetativo, floracao, frutificacao }

enum CategoriaHortalica { folhas, raizes, frutos, ervas }

class HortalicaCatalogo {
  const HortalicaCatalogo({
    required this.id,
    required this.nomePopular,
    required this.nomeCientifico,
    required this.descricao,
    required this.categoria,
    required this.dificuldade,
    required this.ambientes,
    required this.luminosidade,
    required this.temperatura,
    required this.tempoColheita,
    required this.dicasSoloVaso,
    this.imageUrl,
    this.fonte,
    this.germinacaoDias,
    this.alturaCm,
    this.expansaoCm,
    this.espacamentoCm,
    this.longevidadeDias,
    this.climaIndicacao,
    this.mesesSemeadura,
    this.estiloColheita,
  });

  final String id;
  final String nomePopular;
  final String nomeCientifico;
  final String descricao;
  final CategoriaHortalica categoria;
  final NivelDificuldade dificuldade;
  final List<AmbienteCultivo> ambientes;
  final String luminosidade;
  final String temperatura;
  final String tempoColheita;
  final String dicasSoloVaso;
  final String? imageUrl;
  final String? fonte;
  final String? germinacaoDias;
  final double? alturaCm;
  final double? expansaoCm;
  final double? espacamentoCm;
  final int? longevidadeDias;
  final String? climaIndicacao;
  final List<String>? mesesSemeadura;
  final String? estiloColheita;

  String get nome => nomePopular;

  String get categoriaTexto => switch (categoria) {
    CategoriaHortalica.folhas => 'Folhas',
    CategoriaHortalica.raizes => 'Raízes',
    CategoriaHortalica.frutos => 'Frutos',
    CategoriaHortalica.ervas => 'Ervas',
  };

  HortalicaCatalogo copyWith({
    String? nomePopular,
    String? nomeCientifico,
    String? descricao,
    CategoriaHortalica? categoria,
    NivelDificuldade? dificuldade,
    List<AmbienteCultivo>? ambientes,
    String? luminosidade,
    String? temperatura,
    String? tempoColheita,
    String? dicasSoloVaso,
    String? imageUrl,
    String? fonte,
    String? germinacaoDias,
    double? alturaCm,
    double? expansaoCm,
    double? espacamentoCm,
    int? longevidadeDias,
    String? climaIndicacao,
    List<String>? mesesSemeadura,
    String? estiloColheita,
  }) {
    return HortalicaCatalogo(
      id: id,
      nomePopular: nomePopular ?? this.nomePopular,
      nomeCientifico: nomeCientifico ?? this.nomeCientifico,
      descricao: descricao ?? this.descricao,
      categoria: categoria ?? this.categoria,
      dificuldade: dificuldade ?? this.dificuldade,
      ambientes: ambientes ?? this.ambientes,
      luminosidade: luminosidade ?? this.luminosidade,
      temperatura: temperatura ?? this.temperatura,
      tempoColheita: tempoColheita ?? this.tempoColheita,
      dicasSoloVaso: dicasSoloVaso ?? this.dicasSoloVaso,
      imageUrl: imageUrl ?? this.imageUrl,
      fonte: fonte ?? this.fonte,
      germinacaoDias: germinacaoDias ?? this.germinacaoDias,
      alturaCm: alturaCm ?? this.alturaCm,
      expansaoCm: expansaoCm ?? this.expansaoCm,
      espacamentoCm: espacamentoCm ?? this.espacamentoCm,
      longevidadeDias: longevidadeDias ?? this.longevidadeDias,
      climaIndicacao: climaIndicacao ?? this.climaIndicacao,
      mesesSemeadura: mesesSemeadura ?? this.mesesSemeadura,
      estiloColheita: estiloColheita ?? this.estiloColheita,
    );
  }

  String get dificuldadeTexto => switch (dificuldade) {
    NivelDificuldade.facil => 'Fácil',
    NivelDificuldade.medio => 'Médio',
    NivelDificuldade.avancado => 'Avançado',
  };

  String get resumoAmbiente {
    if (ambientes.contains(AmbienteCultivo.indoor) &&
        ambientes.contains(AmbienteCultivo.externo)) {
      return '$dificuldadeTexto · Indoor e exterior';
    }
    return ambientes.contains(AmbienteCultivo.indoor)
        ? '$dificuldadeTexto · Começar indoor'
        : '$dificuldadeTexto · Exterior';
  }
}

const catalogoHortalicas = <HortalicaCatalogo>[
  HortalicaCatalogo(
    id: 'alface',
    nomePopular: 'Alface',
    nomeCientifico: 'Lactuca sativa',
    descricao: 'Hortaliça de folhas macias, indicada para iniciantes e adequada ao cultivo em vasos ou canteiros.',
    categoria: CategoriaHortalica.folhas,
    dificuldade: NivelDificuldade.facil,
    ambientes: [AmbienteCultivo.indoor, AmbienteCultivo.externo],
    luminosidade: 'Sol suave ou luz indireta intensa por 4 a 6 horas.',
    temperatura: '15 °C a 25 °C',
    tempoColheita: '30 a 60 dias',
    dicasSoloVaso: 'Use vaso com 20 cm de profundidade, substrato leve e drenagem eficiente.',
  ),
  HortalicaCatalogo(
    id: 'manjericao',
    nomePopular: 'Manjericão',
    nomeCientifico: 'Ocimum basilicum',
    descricao: 'Erva aromática para cozinhar, que cresce bem em vasos ensolarados e precisa de colheitas frequentes.',
    categoria: CategoriaHortalica.ervas,
    dificuldade: NivelDificuldade.facil,
    ambientes: [AmbienteCultivo.indoor, AmbienteCultivo.externo],
    luminosidade: 'Luz direta intensa por cerca de 6 horas.',
    temperatura: '18 °C a 30 °C',
    tempoColheita: '30 a 45 dias',
    dicasSoloVaso: 'Prefira vaso com 20 cm ou mais e solo fértil que retenha umidade sem encharcar.',
  ),
  HortalicaCatalogo(
    id: 'hortela',
    nomePopular: 'Hortelã',
    nomeCientifico: 'Mentha spicata',
    descricao: 'Planta aromática vigorosa, excelente para vasos individuais e áreas parcialmente iluminadas.',
    categoria: CategoriaHortalica.ervas,
    dificuldade: NivelDificuldade.facil,
    ambientes: [AmbienteCultivo.indoor, AmbienteCultivo.externo],
    luminosidade: 'Meia-sombra ou luz indireta brilhante.',
    temperatura: '15 °C a 28 °C',
    tempoColheita: '45 a 60 dias',
    dicasSoloVaso:
        'Cultive separadamente em vaso com substrato úmido e boa drenagem.',
  ),
  HortalicaCatalogo(
    id: 'tomate-cereja',
    nomePopular: 'Tomate-cereja',
    nomeCientifico: 'Solanum lycopersicum',
    descricao: 'Hortaliça produtiva para sacadas e jardins, que exige suporte e luz solar direta.',
    categoria: CategoriaHortalica.frutos,
    dificuldade: NivelDificuldade.medio,
    ambientes: [AmbienteCultivo.externo],
    luminosidade: 'Sol direto por 6 a 8 horas.',
    temperatura: '20 °C a 28 °C',
    tempoColheita: '60 a 90 dias',
    dicasSoloVaso: 'Use vaso de pelo menos 20 litros, tutor, solo fértil e drenagem eficiente.',
  ),
  HortalicaCatalogo(
    id: 'cenoura',
    nomePopular: 'Cenoura',
    nomeCientifico: 'Daucus carota',
    descricao: 'Raiz comestível que cresce bem em recipientes fundos e solo solto, sem pedras.',
    categoria: CategoriaHortalica.raizes,
    dificuldade: NivelDificuldade.medio,
    ambientes: [AmbienteCultivo.externo],
    luminosidade: 'Sol direto por 6 horas ou mais.',
    temperatura: '16 °C a 24 °C',
    tempoColheita: '70 a 100 dias',
    dicasSoloVaso:
        'Use vaso profundo, solo arenoso e descompactado, sem adubo fresco.',
  ),
  HortalicaCatalogo(
    id: 'morango',
    nomePopular: 'Morango',
    nomeCientifico: 'Fragaria × ananassa',
    descricao: 'Fruta pequena e perfumada que pode ser cultivada em vasos, jardineiras ou sacadas.',
    categoria: CategoriaHortalica.frutos,
    dificuldade: NivelDificuldade.medio,
    ambientes: [AmbienteCultivo.indoor, AmbienteCultivo.externo],
    luminosidade: 'Sol direto ou luz intensa por 6 horas.',
    temperatura: '16 °C a 24 °C',
    tempoColheita: '90 a 150 dias',
    dicasSoloVaso: 'Use substrato fértil e drenante em vaso largo com apoio para os frutos.',
  ),
  HortalicaCatalogo(
    id: 'rucula',
    nomePopular: 'Rúcula',
    nomeCientifico: 'Eruca vesicaria',
    descricao: 'Folha verde de sabor marcante, adequada para colheitas sucessivas em vasos.',
    categoria: CategoriaHortalica.folhas,
    dificuldade: NivelDificuldade.facil,
    ambientes: [AmbienteCultivo.indoor, AmbienteCultivo.externo],
    luminosidade: 'Sol suave ou meia-sombra por 4 a 6 horas.',
    temperatura: '15 °C a 22 °C',
    tempoColheita: '25 a 40 dias',
    dicasSoloVaso:
        'Use vaso raso, substrato leve e irrigação regular sem encharcamento.',
  ),
  HortalicaCatalogo(
    id: 'pepino',
    nomePopular: 'Pepino',
    nomeCientifico: 'Cucumis sativus',
    descricao: 'Hortaliça de crescimento rápido que precisa de vaso amplo, tutor e sol direto.',
    categoria: CategoriaHortalica.frutos,
    dificuldade: NivelDificuldade.medio,
    ambientes: [AmbienteCultivo.externo],
    luminosidade: 'Sol direto por 6 a 8 horas.',
    temperatura: '20 °C a 28 °C',
    tempoColheita: '50 a 70 dias',
    dicasSoloVaso: 'Use vaso de pelo menos 15 litros, substrato fértil e tutor resistente.',
  ),
  HortalicaCatalogo(
    id: 'beterraba',
    nomePopular: 'Beterraba',
    nomeCientifico: 'Beta vulgaris',
    descricao: 'Raiz comestível nutritiva que também fornece folhas próprias para consumo.',
    categoria: CategoriaHortalica.raizes,
    dificuldade: NivelDificuldade.medio,
    ambientes: [AmbienteCultivo.externo],
    luminosidade: 'Sol direto por 5 a 6 horas.',
    temperatura: '15 °C a 24 °C',
    tempoColheita: '55 a 70 dias',
    dicasSoloVaso: 'Use vaso profundo com solo solto, rico e sem pedras.',
  ),
  HortalicaCatalogo(
    id: 'cebolinha',
    nomePopular: 'Cebolinha',
    nomeCientifico: 'Allium schoenoprasum',
    descricao: 'Erva prática para cultivo doméstico, com colheita frequente das folhas.',
    categoria: CategoriaHortalica.ervas,
    dificuldade: NivelDificuldade.facil,
    ambientes: [AmbienteCultivo.indoor, AmbienteCultivo.externo],
    luminosidade: 'Sol suave ou luz indireta intensa por 4 a 6 horas.',
    temperatura: '15 °C a 25 °C',
    tempoColheita: '30 a 45 dias',
    dicasSoloVaso: 'Use vaso com drenagem, substrato leve e irrigação regular.',
  ),
];

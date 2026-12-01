enum AmbienteCultivo { indoor, externo }

enum NivelDificuldade { facil, medio, avancado }

enum FaseCrescimento { semeadura, vegetativo, floracao, frutificacao }

enum CategoriaHortalica { folhas, raizes, frutos, ervas }

String normalizarBuscaHortalica(String texto) => texto
    .toLowerCase()
    .replaceAll(RegExp('[áàâã]'), 'a')
    .replaceAll(RegExp('[éê]'), 'e')
    .replaceAll('í', 'i')
    .replaceAll(RegExp('[óôõ]'), 'o')
    .replaceAll('ú', 'u')
    .replaceAll('ç', 'c');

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

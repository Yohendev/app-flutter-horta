import 'dart:convert';

import 'package:http/http.dart' as http;

import 'catalogo_hortalicas.dart';

class CatalogoApiService {
  CatalogoApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  final Map<String, List<HortalicaCatalogo>> _cache = {};

  static const _slugsIngles = {
    'alface': 'lettuce',
    'manjericao': 'basil',
    'hortela': 'mint',
    'tomate-cereja': 'cherry-tomato',
    'cenoura': 'carrot',
    'morango': 'strawberry',
    'rucula': 'arugula',
    'pepino': 'cucumber',
    'beterraba': 'beetroot',
    'cebolinha': 'chives',
  };

  Future<List<HortalicaCatalogo>> carregarCatalogoInicial(
    List<HortalicaCatalogo> locais,
  ) async {
    final atualizados = await Future.wait(
      locais.take(10).map((item) async {
        try {
          return await _carregarCultivo(item) ?? item;
        } catch (_) {
          return item;
        }
      }),
    );
    return atualizados;
  }

  Future<HortalicaCatalogo?> _carregarCultivo(HortalicaCatalogo item) async {
    final slug = _slugsIngles[item.id] ?? item.id;
    final response = await _client
        .get(Uri.https('www.growstuff.org', '/crops/$slug.json'))
        .timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) return null;

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final descricao = (data['description'] as String?)?.trim();
    final maturityMin = data['median_days_until_maturity_min'];
    final maturityMax = data['median_days_until_maturity_max'];
    final sun = data['sun_requirements'] as String?;
    final rowSpacing = data['median_row_spacing'];
    final hardiness = data['hardiness'] as String?;
    final germMin = data['median_germination_days_min'];
    final germMax = data['median_germination_days_max'];
    final lifespan = data['median_lifespan'];
    final sowMonths = data['median_sow_months'] as List?;
    final harvestStyle = data['harvest_style'] as String?;
    final openfarm = data['openfarm_data'];
    Map<String, dynamic>? openfarmAttributes;
    if (openfarm is Map<String, dynamic>) {
      openfarmAttributes = openfarm['attributes'] as Map<String, dynamic>?;
    }
    final altura = openfarmAttributes?['height'];
    final expansao = openfarmAttributes?['spread'];

    String? foto;
    final photosResponse = await _client
        .get(Uri.https('www.growstuff.org', '/crops/$slug/photos.json'))
        .timeout(const Duration(seconds: 8));
    if (photosResponse.statusCode == 200) {
      final photos = jsonDecode(photosResponse.body);
      if (photos is List && photos.isNotEmpty) {
        final photo = photos.first as Map<String, dynamic>;
        foto =
            photo['fullsize_url'] as String? ??
            photo['thumbnail_url'] as String?;
      }
    }
    foto ??= await _buscarFotoWikimedia(slug);

    final tempo = maturityMin != null || maturityMax != null
        ? '${maturityMin ?? maturityMax} a ${maturityMax ?? maturityMin} dias'
        : item.tempoColheita;

    final luminosidade = sun != null && sun.trim().isNotEmpty
        ? sun
        : item.luminosidade;

    final dicaEspaco = rowSpacing != null
        ? 'Espaçamento aproximado: ${rowSpacing.toString()} cm.'
        : item.dicasSoloVaso;
    final dicaClima = hardiness != null
        ? '$dicaEspaco Clima indicado: $hardiness.'
        : dicaEspaco;
    final germinacao = germMin != null || germMax != null
        ? '${germMin ?? germMax} a ${germMax ?? germMin} dias'
        : null;
    const nomesMeses = [
      'Jan',
      'Fev',
      'Mar',
      'Abr',
      'Mai',
      'Jun',
      'Jul',
      'Ago',
      'Set',
      'Out',
      'Nov',
      'Dez',
    ];
    final meses = sowMonths
        ?.whereType<num>()
        .map((mes) => nomesMeses[(mes.toInt() - 1).clamp(0, 11)])
        .toList();

    return item.copyWith(
      nomePopular:
          ((openfarmAttributes?['name'] as String?) ?? item.nomePopular),
      nomeCientifico:
          (openfarmAttributes?['binomial_name'] as String?) ??
          item.nomeCientifico,
      descricao: descricao != null && descricao.isNotEmpty
          ? descricao
          : item.descricao,
      luminosidade: luminosidade,
      tempoColheita: tempo,
      dicasSoloVaso: dicaClima,
      imageUrl: foto,
      fonte: 'Growstuff',
      germinacaoDias: germinacao,
      alturaCm: altura is num ? altura.toDouble() : null,
      expansaoCm: expansao is num ? expansao.toDouble() : null,
      espacamentoCm: rowSpacing is num ? rowSpacing.toDouble() : null,
      longevidadeDias: lifespan is num ? lifespan.toInt() : null,
      climaIndicacao: hardiness,
      mesesSemeadura: meses,
      estiloColheita: harvestStyle,
    );
  }

  Future<String?> _buscarFotoWikimedia(String slug) async {
    final consulta = slug.replaceAll('-', ' ');
    final uri = Uri.https('commons.wikimedia.org', '/w/api.php', {
      'action': 'query',
      'generator': 'search',
      'gsrsearch': '$consulta plant',
      'gsrnamespace': '6',
      'gsrlimit': '5',
      'prop': 'pageimages',
      'piprop': 'thumbnail',
      'pithumbsize': '900',
      'format': 'json',
      'origin': '*',
    });

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 6));
      if (response.statusCode != 200) return null;
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final pages = data['query']?['pages'] as Map<String, dynamic>?;
      if (pages == null) return null;
      for (final page in pages.values.whereType<Map<String, dynamic>>()) {
        final thumbnail = page['thumbnail'] as Map<String, dynamic>?;
        final source = thumbnail?['source'] as String?;
        if (source != null && source.isNotEmpty) return source;
      }
    } catch (_) {}
    return null;
  }

  Future<List<HortalicaCatalogo>> buscar(String termo) async {
    final consulta = termo.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '-');
    if (consulta.isEmpty) return const [];
    if (_cache.containsKey(consulta)) return _cache[consulta]!;

    final aliases = _slugsIngles.entries
        .where(
          (entry) =>
              entry.key.contains(consulta) || entry.value.contains(consulta),
        )
        .map((entry) => entry.value)
        .toList();
    if (aliases.isEmpty) {
      return const [];
    }

    final encontrados = <HortalicaCatalogo>[];
    for (final slug in aliases.take(10)) {
      try {
        final local = _criarItemRemoto(slug);
        final carregado = await _carregarCultivo(local);
        if (carregado == null || !_validaComoHortalica(carregado)) continue;
        encontrados.add(carregado);
      } catch (_) {}
      if (encontrados.length >= 10) break;
    }

    _cache[consulta] = encontrados;
    return encontrados;
  }

  HortalicaCatalogo _criarItemRemoto(String slug) {
    final nome = slug
        .split('-')
        .map(
          (parte) => parte.isEmpty
              ? parte
              : parte[0].toUpperCase() + parte.substring(1),
        )
        .join(' ');
    return HortalicaCatalogo(
      id: 'grow:$slug',
      nomePopular: nome,
      nomeCientifico: '',
      descricao: 'Hortaliça obtida no catálogo Growstuff.',
      categoria: _categoriaGrowstuff(nome),
      dificuldade: NivelDificuldade.medio,
      ambientes: const [AmbienteCultivo.indoor, AmbienteCultivo.externo],
      luminosidade: 'Informação não disponível.',
      temperatura: 'Varia conforme o clima.',
      tempoColheita: 'Informação não disponível.',
      dicasSoloVaso: 'Consulte as orientações do cultivo.',
    );
  }

  CategoriaHortalica _categoriaGrowstuff(String nome) {
    final texto = nome.toLowerCase();
    if (texto.contains('carrot') ||
        texto.contains('beet') ||
        texto.contains('radish') ||
        texto.contains('turnip')) {
      return CategoriaHortalica.raizes;
    }
    if (texto.contains('basil') ||
        texto.contains('mint') ||
        texto.contains('chive') ||
        texto.contains('herb')) {
      return CategoriaHortalica.ervas;
    }
    if (texto.contains('tomato') ||
        texto.contains('cucumber') ||
        texto.contains('strawberry') ||
        texto.contains('pepper')) {
      return CategoriaHortalica.frutos;
    }
    return CategoriaHortalica.folhas;
  }

  bool _validaComoHortalica(HortalicaCatalogo item) {
    final texto = '${item.nomePopular} ${item.descricao}'.toLowerCase();
    const excluidas = [
      'filme',
      'música',
      'canção',
      'banda',
      'jogo',
      'empresa',
      'futebol',
    ];
    return !excluidas.any((termo) => texto.contains(termo));
  }

  void dispose() => _client.close();
}

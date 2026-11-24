import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/catalogo_api_service.dart';
import '../data/catalogo_hortalicas.dart';

class CatalogoController extends ChangeNotifier {
  CatalogoController({CatalogoApiService? apiService})
    : _apiService = apiService ?? CatalogoApiService() {
    unawaited(_carregarCatalogoInicial());
  }

  final CatalogoApiService _apiService;
  final Set<String> _favoritos = {};
  final Set<String> _emCultivo = {};
  final Map<String, FaseCrescimento> _fases = {};
  final Map<String, HortalicaCatalogo> _extras = {};
  List<HortalicaCatalogo> _catalogoExibido = catalogoHortalicas
      .take(10)
      .toList();
  List<HortalicaCatalogo> _resultadosBusca = [];
  bool _buscando = false;
  String? _erroBusca;

  List<HortalicaCatalogo> get favoritos {
    final favoritos = <HortalicaCatalogo>[];
    final nomes = <String>{};
    for (final item in [..._catalogoExibido, ..._extras.values]) {
      if (_favoritos.contains(item.id) &&
          nomes.add(item.nome.toLowerCase().trim())) {
        favoritos.add(item);
      }
    }
    return favoritos;
  }

  List<HortalicaCatalogo> get resultadosBusca =>
      List.unmodifiable(_resultadosBusca);
  bool get buscando => _buscando;
  String? get erroBusca => _erroBusca;
  List<HortalicaCatalogo> get catalogoExibido =>
      List.unmodifiable(_catalogoExibido);

  Future<void> _carregarCatalogoInicial() async {
    try {
      _catalogoExibido = await _apiService.carregarCatalogoInicial(
        catalogoHortalicas.take(10).toList(),
      );
      notifyListeners();
    } catch (_) {}
  }

  bool isFavorito(String id) => _favoritos.contains(id);

  bool estaEmCultivo(String id) => _emCultivo.contains(id);

  FaseCrescimento fase(String id) => _fases[id] ?? FaseCrescimento.semeadura;

  Future<void> buscar(String termo) async {
    final consulta = termo.trim().toLowerCase();
    _erroBusca = null;

    final locais = _catalogoExibido.where((item) {
      return consulta.isEmpty ||
          item.nome.toLowerCase().contains(consulta) ||
          item.nomeCientifico.toLowerCase().contains(consulta);
    }).toList();

    if (consulta.isEmpty) {
      _resultadosBusca = locais;
      _buscando = false;
      notifyListeners();
      return;
    }

    _buscando = true;
    notifyListeners();

    try {
      final remotos = await _apiService.buscar(consulta);
      final ids = <String>{};
      final encontrados = <HortalicaCatalogo>[];

      for (final item in [...locais, ...remotos]) {
        final chave = item.nome.toLowerCase();
        if (!ids.add(chave)) continue;
        _extras[item.id] = item;
        encontrados.add(item);
        if (encontrados.length >= 10) break;
      }
      _resultadosBusca = encontrados;
    } catch (_) {
      _erroBusca =
          'Busca online indisponível. Exibindo resultados do catálogo local.';
      _resultadosBusca = locais;
    } finally {
      _buscando = false;
      notifyListeners();
    }
  }

  void alternarFavorito(String id) {
    if (_favoritos.contains(id)) {
      _favoritos.remove(id);
    } else {
      _favoritos.add(id);
    }
    notifyListeners();
  }

  void marcarEmCultivo(String id) {
    _emCultivo.add(id);
    _favoritos.remove(id);
    _fases.putIfAbsent(id, () => FaseCrescimento.semeadura);
    notifyListeners();
  }

  void marcarFase(String id, FaseCrescimento fase) {
    _fases[id] = fase;
    notifyListeners();
  }

  void arquivarCultivo(String id) {
    _emCultivo.remove(id);
    _fases.remove(id);
    notifyListeners();
  }

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }
}

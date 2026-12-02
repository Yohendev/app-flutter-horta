import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/catalogo_api_service.dart';
import '../data/catalogo_hortalicas.dart';
import '../modelos/hortalica_catalogo.dart';

class CatalogoController extends ChangeNotifier {
  CatalogoController({CatalogoApiService? apiService})
    : _apiService = apiService ?? CatalogoApiService() {
    unawaited(_carregarCatalogoInicial());
  }

  final CatalogoApiService _apiService;
  final Set<String> _favoritos = {};
  final Set<String> _emCultivo = {};
  final Map<String, FaseCrescimento> _fases = {};
  final _hortalicas = {for (final item in catalogoHortalicas) item.id: item};
  List<String> _idsBusca = [];
  int _buscaAtual = 0;
  bool _descartado = false;
  bool _buscando = false;
  String? _erroBusca;

  List<HortalicaCatalogo> get favoritos =>
      _hortalicas.values.where((item) => _favoritos.contains(item.id)).toList();

  List<HortalicaCatalogo> get resultadosBusca =>
      List.unmodifiable(_idsBusca.map((id) => _hortalicas[id]!));
  bool get buscando => _buscando;
  String? get erroBusca => _erroBusca;
  List<HortalicaCatalogo> get catalogoExibido =>
      List.unmodifiable(_hortalicas.values);

  HortalicaCatalogo? hortalicaPorId(String? id) => _hortalicas[id];

  Future<void> _carregarCatalogoInicial() async {
    try {
      final atualizados = await _apiService.carregarCatalogoInicial(
        catalogoHortalicas.take(10).toList(),
      );
      if (_descartado) return;
      for (final item in atualizados) {
        // Um fallback local não deve apagar dados já obtidos pela busca.
        if (item.fonte != null || _hortalicas[item.id]?.fonte == null) {
          _hortalicas[item.id] = item;
        }
      }
      notifyListeners();
    } catch (_) {}
  }

  bool isFavorito(String id) => _favoritos.contains(id);

  bool estaEmCultivo(String id) => _emCultivo.contains(id);

  FaseCrescimento fase(String id) => _fases[id] ?? FaseCrescimento.semeadura;

  Future<void> buscar(String termo) async {
    final consulta = termo.trim().toLowerCase();
    final busca = ++_buscaAtual;
    _erroBusca = null;

    final locais = catalogoExibido
        .where((item) {
          final termoNormalizado = normalizarBuscaHortalica(consulta);
          return termoNormalizado.isEmpty ||
              normalizarBuscaHortalica(item.nome).contains(termoNormalizado) ||
              normalizarBuscaHortalica(item.nomeCientifico)
                  .contains(termoNormalizado) ||
              item.id.contains(termoNormalizado);
        })
        .map((item) => item.id);

    if (consulta.isEmpty) {
      _idsBusca = locais.toList();
      _buscando = false;
      notifyListeners();
      return;
    }

    _buscando = true;
    _idsBusca = locais.toList();
    notifyListeners();

    try {
      final remotos = await _apiService.buscar(consulta);
      if (_descartado || busca != _buscaAtual) return;
      for (final item in remotos) {
        _hortalicas[item.id] = item;
      }
      _idsBusca = {...locais, ...remotos.map((item) => item.id)}.toList();
    } catch (_) {
      if (_descartado || busca != _buscaAtual) return;
      _erroBusca =
          'Busca online indisponível. Exibindo resultados do catálogo local.';
    }
    _buscando = false;
    notifyListeners();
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

  List<String> exportarFavoritos() => List.unmodifiable(_favoritos);

  Map<String, FaseCrescimento> exportarFases() => Map.unmodifiable(_fases);

  void restaurarEstado({
    required Iterable<String> emCultivo,
    required Iterable<String> favoritos,
    required Map<String, FaseCrescimento> fases,
  }) {
    _emCultivo
      ..clear()
      ..addAll(emCultivo);
    _favoritos
      ..clear()
      ..addAll(favoritos.where((id) => !_emCultivo.contains(id)));
    _fases
      ..clear()
      ..addAll(fases);
    notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    _apiService.dispose();
    super.dispose();
  }
}

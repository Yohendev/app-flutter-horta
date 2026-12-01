import 'dart:async';

import 'package:flutter/material.dart';

import '../controllers/catalogo_controller.dart';
import '../modelos/hortalica_catalogo.dart';
import '../pages/ficha_hortalica_page.dart';
import 'catalog_image.dart';

export '../pages/ficha_hortalica_page.dart'
    show FichaHortalicaPage, CultivarCatalogo, DadosHortalica;
export 'catalog_image.dart' show CatalogImage;

typedef AbrirFichaCatalogo = void Function(HortalicaCatalogo hortalica);

enum _FiltroCatalogo {
  tudo('Tudo'),
  folhas('Folhas'),
  raizes('Raízes'),
  frutos('Frutos'),
  ervas('Ervas'),
  indoor('Começar indoor'),
  externo('Plantar do lado de fora');

  const _FiltroCatalogo(this.label);
  final String label;

  bool aceita(HortalicaCatalogo item) => switch (this) {
    tudo => true,
    folhas => item.categoria == CategoriaHortalica.folhas,
    raizes => item.categoria == CategoriaHortalica.raizes,
    frutos => item.categoria == CategoriaHortalica.frutos,
    ervas => item.categoria == CategoriaHortalica.ervas,
    indoor => item.ambientes.contains(AmbienteCultivo.indoor),
    externo => item.ambientes.contains(AmbienteCultivo.externo),
  };
}

/// Seção com busca, filtros de categoria e catálogo em grade de hortaliças.
class SecaoCatalogoHortalicas extends StatefulWidget {
  const SecaoCatalogoHortalicas({
    super.key,
    required this.controller,
    required this.onOpen,
  });

  final CatalogoController controller;
  final AbrirFichaCatalogo onOpen;

  @override
  State<SecaoCatalogoHortalicas> createState() =>
      _SecaoCatalogoHortalicasState();
}

class _SecaoCatalogoHortalicasState extends State<SecaoCatalogoHortalicas> {
  _FiltroCatalogo _filtro = _FiltroCatalogo.tudo;
  final TextEditingController _buscaController = TextEditingController();
  Timer? _debounce;
  String _termo = '';

  List<HortalicaCatalogo> get _itens {
    var base = widget.controller.catalogoExibido;
    if (_termo.isNotEmpty) {
      final t = normalizarBuscaHortalica(_termo);
      final locais = widget.controller.catalogoExibido.where(
        (i) =>
            normalizarBuscaHortalica(i.nome).contains(t) ||
            normalizarBuscaHortalica(i.nomeCientifico).contains(t) ||
            i.id.contains(t),
      );
      final ids = <String>{};
      base = [
        ...locais,
        ...widget.controller.resultadosBusca,
      ].where((i) => ids.add(i.id)).toList();
    }
    return base.where((i) => _filtro.aceita(i)).toList();
  }

  void _buscar(String valor) {
    _debounce?.cancel();
    _termo = valor;
    setState(() {});
    _debounce = Timer(const Duration(milliseconds: 500), () {
      widget.controller.buscar(valor);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _buscaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'O que cultivar',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _buscaController,
            onChanged: _buscar,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Pesquisar hortaliça pelo nome',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _termo.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Limpar pesquisa',
                      onPressed: () {
                        _buscaController.clear();
                        _buscar('');
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          if (widget.controller.buscando) ...[
            const SizedBox(height: 10),
            const LinearProgressIndicator(),
          ],
          if (widget.controller.erroBusca != null) ...[
            const SizedBox(height: 8),
            Text(
              widget.controller.erroBusca!,
              style: const TextStyle(color: Color(0xFF718078), fontSize: 12),
            ),
          ],
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final f in _FiltroCatalogo.values) ...[
                  _FiltroCatalogoChip(
                    label: f.label,
                    selecionado: _filtro == f,
                    onTap: () => setState(() => _filtro = f),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_itens.isEmpty &&
              _termo.isNotEmpty &&
              !widget.controller.buscando)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 42,
                    color: Color(0xFF97BA7F),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Nenhuma hortaliça encontrada.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Tente pesquisar outra espécie pelo nome.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF718078), fontSize: 12),
                  ),
                ],
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _itens.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 238,
              ),
              itemBuilder: (context, index) {
                final item = _itens[index];
                return _CardHortalicaCatalogo(
                  hortalica: item,
                  favorito: widget.controller.isFavorito(item.id),
                  onFavorite: () => widget.controller.alternarFavorito(item.id),
                  onOpen: () => widget.onOpen(item),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _FiltroCatalogoChip extends StatelessWidget {
  const _FiltroCatalogoChip({
    required this.label,
    required this.selecionado,
    required this.onTap,
  });

  final String label;
  final bool selecionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selecionado,
      onSelected: (_) => onTap(),
      selectedColor: const Color(0xFF97BA7F),
      labelStyle: TextStyle(
        color: selecionado ? Colors.white : const Color(0xFF627168),
        fontWeight: FontWeight.w700,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }
}

class _CardHortalicaCatalogo extends StatelessWidget {
  const _CardHortalicaCatalogo({
    required this.hortalica,
    required this.favorito,
    required this.onFavorite,
    required this.onOpen,
  });

  final HortalicaCatalogo hortalica;
  final bool favorito;
  final VoidCallback onFavorite;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                CatalogImage(
                  imageUrl: hortalica.imageUrl,
                  height: 145,
                  iconSize: 72,
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: favorito
                          ? 'Remover da lista de desejos'
                          : 'Adicionar à lista de desejos',
                      onPressed: onFavorite,
                      icon: Icon(
                        favorito ? Icons.favorite : Icons.favorite_border,
                        color: const Color(0xFFF9998D),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(11, 9, 11, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hortalica.nome,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hortalica.resumoAmbiente,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF718078),
                        fontSize: 11,
                        height: 1.2,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      hortalica.categoriaTexto,
                      style: const TextStyle(
                        color: Color(0xFF97BA7F),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lista de desejos exibindo as hortaliças marcadas como favoritas.
class ListaDesejosCatalogo extends StatelessWidget {
  const ListaDesejosCatalogo({
    super.key,
    required this.controller,
    required this.onCultivar,
    required this.onOpen,
  });

  final CatalogoController controller;
  final CultivarCatalogo onCultivar;
  final AbrirFichaCatalogo onOpen;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final itens = controller.favoritos;
        if (itens.isEmpty) {
          return const Text(
            'Nenhuma hortalica na lista de desejos.',
            style: TextStyle(color: Color(0xFF718078)),
          );
        }
        return Column(
          children: [
            for (final item in itens) ...[
              Material(
                color: const Color(0xFFFFF2EB),
                borderRadius: BorderRadius.circular(19),
                child: InkWell(
                  onTap: () => onOpen(item),
                  borderRadius: BorderRadius.circular(19),
                  child: Padding(
                    padding: const EdgeInsets.all(13),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 63,
                          height: 63,
                          child: Icon(
                            Icons.eco_rounded,
                            size: 42,
                            color: Color(0xFF76A067),
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.nome,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                item.resumoAmbiente,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF7C7772),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          key: ValueKey('wishlist-cultivar-${item.id}'),
                          tooltip: 'Adicionar ${item.nome} ao cultivo',
                          onPressed: () => onCultivar(item),
                          icon: const Icon(
                            Icons.add_circle_outline_rounded,
                            color: Color(0xFFF9998D),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        );
      },
    );
  }
}

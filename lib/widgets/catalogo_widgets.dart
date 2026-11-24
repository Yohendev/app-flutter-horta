import 'package:flutter/material.dart';

import 'dart:async';

import '../controllers/catalogo_controller.dart';
import '../data/catalogo_hortalicas.dart';

typedef AbrirFichaCatalogo = void Function(HortalicaCatalogo hortalica);
typedef CultivarCatalogo = void Function(HortalicaCatalogo hortalica);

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

enum _FiltroCatalogo { tudo, folhas, raizes, frutos, ervas, indoor, externo }

class _SecaoCatalogoHortalicasState extends State<SecaoCatalogoHortalicas> {
  _FiltroCatalogo _filtro = _FiltroCatalogo.tudo;
  final TextEditingController _buscaController = TextEditingController();
  Timer? _debounce;
  String _termo = '';

  List<HortalicaCatalogo> get _itens {
    var base = widget.controller.catalogoExibido;
    if (_termo.isNotEmpty) {
      final locais = widget.controller.catalogoExibido.where((item) {
        final termo = _termo.toLowerCase();
        return item.nome.toLowerCase().contains(termo) ||
            item.nomeCientifico.toLowerCase().contains(termo);
      });
      final ids = <String>{};
      base = [
        ...locais,
        ...widget.controller.resultadosBusca,
      ].where((item) => ids.add(item.nome.toLowerCase())).take(10).toList();
    }
    return base.where((item) {
      return switch (_filtro) {
        _FiltroCatalogo.tudo => true,
        _FiltroCatalogo.folhas => item.categoria == CategoriaHortalica.folhas,
        _FiltroCatalogo.raizes => item.categoria == CategoriaHortalica.raizes,
        _FiltroCatalogo.frutos => item.categoria == CategoriaHortalica.frutos,
        _FiltroCatalogo.ervas => item.categoria == CategoriaHortalica.ervas,
        _FiltroCatalogo.indoor => item.ambientes.contains(
          AmbienteCultivo.indoor,
        ),
        _FiltroCatalogo.externo => item.ambientes.contains(
          AmbienteCultivo.externo,
        ),
      };
    }).toList();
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
      builder: (context, _) {
        return Column(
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
                  _FiltroCatalogoChip(
                    label: 'Tudo',
                    selecionado: _filtro == _FiltroCatalogo.tudo,
                    onTap: () => setState(() => _filtro = _FiltroCatalogo.tudo),
                  ),
                  const SizedBox(width: 8),
                  _FiltroCatalogoChip(
                    label: 'Folhas',
                    selecionado: _filtro == _FiltroCatalogo.folhas,
                    onTap: () =>
                        setState(() => _filtro = _FiltroCatalogo.folhas),
                  ),
                  const SizedBox(width: 8),
                  _FiltroCatalogoChip(
                    label: 'Raízes',
                    selecionado: _filtro == _FiltroCatalogo.raizes,
                    onTap: () =>
                        setState(() => _filtro = _FiltroCatalogo.raizes),
                  ),
                  const SizedBox(width: 8),
                  _FiltroCatalogoChip(
                    label: 'Frutos',
                    selecionado: _filtro == _FiltroCatalogo.frutos,
                    onTap: () =>
                        setState(() => _filtro = _FiltroCatalogo.frutos),
                  ),
                  const SizedBox(width: 8),
                  _FiltroCatalogoChip(
                    label: 'Ervas',
                    selecionado: _filtro == _FiltroCatalogo.ervas,
                    onTap: () =>
                        setState(() => _filtro = _FiltroCatalogo.ervas),
                  ),
                  const SizedBox(width: 8),
                  _FiltroCatalogoChip(
                    label: 'Começar indoor',
                    selecionado: _filtro == _FiltroCatalogo.indoor,
                    onTap: () =>
                        setState(() => _filtro = _FiltroCatalogo.indoor),
                  ),
                  const SizedBox(width: 8),
                  _FiltroCatalogoChip(
                    label: 'Plantar do lado de fora',
                    selecionado: _filtro == _FiltroCatalogo.externo,
                    onTap: () =>
                        setState(() => _filtro = _FiltroCatalogo.externo),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (_itens.isEmpty &&
                _termo.isNotEmpty &&
                !widget.controller.buscando)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 28,
                ),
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
                    onFavorite: () =>
                        widget.controller.alternarFavorito(item.id),
                    onOpen: () => widget.onOpen(item),
                  );
                },
              ),
          ],
        );
      },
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

class CatalogImage extends StatelessWidget {
  const CatalogImage({
    super.key,
    required this.imageUrl,
    required this.height,
    required this.iconSize,
    this.borderRadius = 22,
  });

  final String? imageUrl;
  final double height;
  final double iconSize;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFEAF1E4),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: imageUrl == null
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.eco_rounded,
                  size: iconSize,
                  color: const Color(0xFF76A067),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Foto indisponível',
                  style: TextStyle(
                    color: Color(0xFF718078),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            )
          : Image.network(
              imageUrl!,
              fit: BoxFit.cover,
              width: double.infinity,
              height: height,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Carregando foto',
                      style: TextStyle(
                        color: const Color(0xFF718078),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                );
              },
              errorBuilder: (context, error, stackTrace) => Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.eco_rounded,
                    size: iconSize,
                    color: const Color(0xFF76A067),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Foto indisponível',
                    style: TextStyle(
                      color: Color(0xFF718078),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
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

class FichaHortalicaPage extends StatelessWidget {
  const FichaHortalicaPage({
    super.key,
    required this.hortalica,
    required this.controller,
    required this.onCultivar,
  });

  final HortalicaCatalogo hortalica;
  final CatalogoController controller;
  final CultivarCatalogo onCultivar;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final favorito = controller.isFavorito(hortalica.id);
        final emCultivo = controller.estaEmCultivo(hortalica.id);

        return Scaffold(
          backgroundColor: const Color(0xFFF8F8F3),
          appBar: AppBar(
            backgroundColor: const Color(0xFFF8F8F3),
            title: Text(hortalica.nome),
            actions: [
              IconButton(
                tooltip: favorito
                    ? 'Remover da lista de desejos'
                    : 'Adicionar à lista de desejos',
                onPressed: () => controller.alternarFavorito(hortalica.id),
                icon: Icon(
                  favorito ? Icons.favorite : Icons.favorite_border,
                  color: const Color(0xFFF9998D),
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 30),
            children: [
              CatalogImage(
                imageUrl: hortalica.imageUrl,
                height: 220,
                iconSize: 120,
                borderRadius: 28,
              ),
              const SizedBox(height: 18),
              Text(
                hortalica.nome,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                hortalica.nomeCientifico.isEmpty
                    ? 'Nome científico não informado pela fonte'
                    : hortalica.nomeCientifico,
                style: const TextStyle(
                  fontSize: 16,
                  fontStyle: FontStyle.italic,
                  color: Color(0xFF718078),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                hortalica.descricao,
                style: const TextStyle(fontSize: 15, height: 1.45),
              ),
              if (hortalica.fonte != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Fonte: ${hortalica.fonte}',
                  style: const TextStyle(
                    color: Color(0xFF718078),
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _InfoChip(
                    icon: Icons.category_outlined,
                    text: 'Categoria: ${hortalica.categoriaTexto}',
                  ),
                  _InfoChip(
                    icon: Icons.wb_sunny_outlined,
                    text: hortalica.luminosidade,
                  ),
                  _InfoChip(
                    icon: Icons.thermostat_outlined,
                    text: hortalica.temperatura,
                  ),
                  _InfoChip(
                    icon: Icons.schedule_outlined,
                    text: 'Colheita: ${hortalica.tempoColheita}',
                  ),
                  _InfoChip(
                    icon: Icons.trending_up,
                    text: 'Dificuldade: ${hortalica.dificuldadeTexto}',
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Solo e vaso',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(hortalica.dicasSoloVaso),
                    if (hortalica.germinacaoDias != null) ...[
                      const SizedBox(height: 8),
                      Text('Germinação: ${hortalica.germinacaoDias}'),
                    ],
                    if (hortalica.espacamentoCm != null)
                      Text(
                        'Espaçamento: ${hortalica.espacamentoCm!.toStringAsFixed(0)} cm',
                      ),
                    if (hortalica.alturaCm != null)
                      Text(
                        'Altura aproximada: ${hortalica.alturaCm!.toStringAsFixed(0)} cm',
                      ),
                    if (hortalica.expansaoCm != null)
                      Text(
                        'Expansão aproximada: ${hortalica.expansaoCm!.toStringAsFixed(0)} cm',
                      ),
                    if (hortalica.longevidadeDias != null)
                      Text(
                        'Vida aproximada: ${hortalica.longevidadeDias} dias',
                      ),
                    if (hortalica.mesesSemeadura != null)
                      Text(
                        'Meses de semeadura: ${hortalica.mesesSemeadura!.join(', ')}',
                      ),
                    if (hortalica.estiloColheita != null)
                      Text('Forma de colheita: ${hortalica.estiloColheita}'),
                    if (hortalica.climaIndicacao != null)
                      Text('Clima indicado: ${hortalica.climaIndicacao}'),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: emCultivo ? null : () => onCultivar(hortalica),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF97BA7F),
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: Icon(emCultivo ? Icons.check_rounded : Icons.add_rounded),
                label: Text(
                  emCultivo
                      ? 'Já está em minhas plantas'
                      : 'Adicionar ao cultivo',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 350),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: const Color(0xFF97BA7F)),
          const SizedBox(width: 7),
          Flexible(child: Text(text, style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }
}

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

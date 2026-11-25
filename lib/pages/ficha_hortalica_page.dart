import 'package:flutter/material.dart';

import '../controllers/catalogo_controller.dart';
import '../data/catalogo_hortalicas.dart';
import '../widgets/catalog_image.dart';

typedef CultivarCatalogo = void Function(HortalicaCatalogo hortalica);

/// Tela de ficha técnica detalhada de uma hortaliça do catálogo.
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

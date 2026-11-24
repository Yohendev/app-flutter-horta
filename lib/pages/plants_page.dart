part of '../main.dart';

class PlantsPage extends StatelessWidget {
  const PlantsPage({
    super.key,
    required this.plantas,
    required this.onOpenPlant,
    required this.onAddPlant,
    required this.catalogoController,
    required this.onCultivarCatalogo,
    required this.onOpenCatalogo,
  });
  final List<Planta> plantas;
  final ValueChanged<Planta> onOpenPlant;
  final VoidCallback onAddPlant;
  final CatalogoController catalogoController;
  final CultivarCatalogo onCultivarCatalogo;
  final AbrirFichaCatalogo onOpenCatalogo;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 110),
      children: [
        const Text(
          'Minhas plantas',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 5),
        const Text(
          'Acompanhe a saúde da sua horta.',
          style: TextStyle(color: Color(0xFF718078)),
        ),
        const SizedBox(height: 23),
        TextField(
          readOnly: true,
          decoration: InputDecoration(
            hintText: 'Buscar uma planta',
            prefixIcon: const Icon(Icons.search_rounded),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(17),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 25),
        if (plantas.isEmpty) ...[
          const Text('Nenhuma planta no cultivo ativo.'),
          const SizedBox(height: 13),
        ],
        for (final planta in plantas) ...[
          _PlantGridCard(
            planta: planta,
            catalogoController: catalogoController,
            onTap: () => onOpenPlant(planta),
          ),
          const SizedBox(height: 13),
        ],
        _AddPlantCard(onTap: onAddPlant),
        const SizedBox(height: 28),
        const Text(
          'Na sua lista de desejos',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 13),
        ListaDesejosCatalogo(
          controller: catalogoController,
          onCultivar: onCultivarCatalogo,
          onOpen: onOpenCatalogo,
        ),
      ],
    );
  }
}

/// Card de exibição da planta cadastrada na listagem.
class _PlantGridCard extends StatelessWidget {
  const _PlantGridCard({
    required this.planta,
    required this.catalogoController,
    required this.onTap,
  });
  final Planta planta;
  final CatalogoController catalogoController;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    HortalicaCatalogo? catalogado;
    for (final item in catalogoController.catalogoExibido) {
      if (item.nome == planta.apelido ||
          item.nomeCientifico == planta.especie.nomeCientifico) {
        catalogado = item;
        break;
      }
    }

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CatalogImage(
                imageUrl: catalogado?.imageUrl,
                height: 186,
                iconSize: 96,
                borderRadius: 18,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      planta.apelido,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  _HealthPill(estado: planta.estado),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${_diasDeCultivo(planta)} dias de cultivo',
                style: TextStyle(color: Color(0xFF78847C), fontSize: 12),
              ),
              if (catalogado != null) ...[
                const SizedBox(height: 10),
                DropdownButtonFormField<FaseCrescimento>(
                  initialValue: catalogoController.fase(catalogado.id),
                  decoration: const InputDecoration(
                    labelText: 'Fase de crescimento',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: FaseCrescimento.semeadura,
                      child: Text('Semeadura'),
                    ),
                    DropdownMenuItem(
                      value: FaseCrescimento.vegetativo,
                      child: Text('Vegetativo'),
                    ),
                    DropdownMenuItem(
                      value: FaseCrescimento.floracao,
                      child: Text('Floração'),
                    ),
                    DropdownMenuItem(
                      value: FaseCrescimento.frutificacao,
                      child: Text('Frutificação'),
                    ),
                  ],
                  onChanged: (fase) {
                    if (fase != null) {
                      catalogoController.marcarFase(catalogado!.id, fase);
                    }
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Indicador em formato de pílula para o estado de saúde da planta.
class _HealthPill extends StatelessWidget {
  const _HealthPill({required this.estado});
  final EstadoPlanta estado;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0xFFEAF3E5),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      switch (estado) {
        EstadoPlanta.cadastrada => 'Cadastrada',
        EstadoPlanta.saudavel => 'Saudável',
        EstadoPlanta.precisaDeCuidado => 'Precisa ser regada',
        EstadoPlanta.emDiagnostico => 'Em diagnóstico',
        EstadoPlanta.comDeficiencia => 'Com deficiência',
        EstadoPlanta.emRecuperacao => 'Em recuperação',
        EstadoPlanta.arquivada => 'Arquivada',
      },
      style: TextStyle(
        color: Color(0xFF56834B),
        fontSize: 11,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

class _CadastroPlantaDialog extends StatefulWidget {
  const _CadastroPlantaDialog();

  @override
  State<_CadastroPlantaDialog> createState() => _CadastroPlantaDialogState();
}

class _CadastroPlantaDialogState extends State<_CadastroPlantaDialog> {
  final _formulario = GlobalKey<FormState>();
  String _nome = '';
  String _nomeCientifico = '';

  void _salvar() {
    final formulario = _formulario.currentState!;
    if (!formulario.validate()) return;
    formulario.save();
    Navigator.pop(
      context,
      EspeciePlanta(nomePopular: _nome, nomeCientifico: _nomeCientifico),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Adicionar planta'),
    scrollable: true,
    content: Form(
      key: _formulario,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Nome da planta'),
            validator: (valor) => (valor ?? '').trim().isEmpty
                ? 'Informe o nome da planta.'
                : null,
            onSaved: (valor) => _nome = valor!.trim(),
          ),
          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Nome científico (opcional)',
            ),
            onSaved: (valor) => _nomeCientifico = (valor ?? '').trim(),
            onFieldSubmitted: (_) => _salvar(),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(onPressed: _salvar, child: const Text('Adicionar')),
    ],
  );
}

/// Botão em formato de card tracejado para adicionar novas plantas.
class _AddPlantCard extends StatelessWidget {
  const _AddPlantCard({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(21),
      child: Container(
        height: 82,
        decoration: BoxDecoration(
          border: Border.all(color: _sage.withValues(alpha: .45), width: 1.5),
          borderRadius: BorderRadius.circular(21),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_circle_outline_rounded, color: _sage),
            SizedBox(width: 8),
            Text(
              'Adicionar outra planta',
              style: TextStyle(fontWeight: FontWeight.w700, color: _sage),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Item da lista de desejos (Wishlist) para futuras plantas

/// Página de Guia de Cuidados com dicas e boas práticas de jardinagem.

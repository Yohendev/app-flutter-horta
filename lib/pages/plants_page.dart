part of '../main.dart';

/// Página de listagem de plantas em cultivo ativo e lista de desejos.
class PlantsPage extends StatefulWidget {
  const PlantsPage({
    super.key,
    required this.plantas,
    required this.onOpenPlant,
    required this.onOpenHome,
    required this.onAddCustomPlant,
    required this.catalogoController,
    required this.onCultivarCatalogo,
    required this.onOpenCatalogo,
  });

  final List<Planta> plantas;
  final ValueChanged<Planta> onOpenPlant;
  final VoidCallback onOpenHome;
  final VoidCallback onAddCustomPlant;
  final CatalogoController catalogoController;
  final CultivarCatalogo onCultivarCatalogo;
  final AbrirFichaCatalogo onOpenCatalogo;

  @override
  State<PlantsPage> createState() => _PlantsPageState();
}

enum _FiltroCultivo {
  todas('Todas'),
  precisaCuidado('Precisa de cuidado'),
  saudaveis('Saudáveis'),
  comDeficiencia('Com deficiência');

  const _FiltroCultivo(this.label);
  final String label;
}

class _PlantsPageState extends State<PlantsPage> {
  final _busca = TextEditingController();
  _FiltroCultivo _filtro = _FiltroCultivo.todas;

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.catalogoController,
    builder: (context, _) => _buildList(),
  );

  Widget _buildList() {
    final consulta = _normalizarNome(_busca.text);
    final plantas = <(Planta, HortalicaCatalogo?)>[];
    for (final planta in widget.plantas) {
      final hortalica = widget.catalogoController.hortalicaPorId(
        planta.especie.catalogoId,
      );
      final casaFiltro = switch (_filtro) {
        _FiltroCultivo.todas => true,
        _FiltroCultivo.precisaCuidado =>
          planta.estado == EstadoPlanta.precisaDeCuidado,
        _FiltroCultivo.saudaveis => planta.estado == EstadoPlanta.saudavel,
        _FiltroCultivo.comDeficiencia =>
          planta.estado == EstadoPlanta.comDeficiencia ||
              planta.estado == EstadoPlanta.emRecuperacao,
      };
      if (casaFiltro &&
          (consulta.isEmpty ||
              _normalizarNome(planta.apelido).contains(consulta) ||
              _normalizarNome(hortalica?.nome ?? planta.especie.nomePopular)
                  .contains(consulta))) {
        plantas.add((planta, hortalica));
      }
    }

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
        const SizedBox(height: 12),
        TextField(
          controller: _busca,
          onChanged: (_) => setState(() {}),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Buscar uma planta',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _busca.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Limpar busca',
                    onPressed: () => setState(_busca.clear),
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
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _FiltroCultivo.values
                .map(
                  (f) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      label: Text(f.label, style: const TextStyle(fontSize: 12)),
                      selected: _filtro == f,
                      selectedColor: const Color(0xFFEAF3E5),
                      onSelected: (_) => setState(() => _filtro = f),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 10),
        _AddPlantCard(onTap: widget.onOpenHome),
        TextButton(
          onPressed: widget.onAddCustomPlant,
          child: const Text('Cadastrar planta livre'),
        ),
        const SizedBox(height: 13),
        if (plantas.isEmpty) ...[
          Text(
            consulta.isEmpty && _filtro == _FiltroCultivo.todas
                ? 'Nenhuma planta no cultivo ativo.'
                : 'Nenhuma planta encontrada.',
          ),
          const SizedBox(height: 13),
        ],
        for (final (planta, hortalica) in plantas) ...[
          _PlantGridCard(
            key: ValueKey(planta.id),
            planta: planta,
            hortalica: hortalica,
            catalogoController: widget.catalogoController,
            onTap: () => widget.onOpenPlant(planta),
          ),
          const SizedBox(height: 13),
        ],
        const SizedBox(height: 15),
        const Text(
          'Na sua lista de desejos',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 13),
        ListaDesejosCatalogo(
          controller: widget.catalogoController,
          onCultivar: widget.onCultivarCatalogo,
          onOpen: widget.onOpenCatalogo,
        ),
      ],
    );
  }
}

const _acentosBusca = {
  'a': '[àáâãäå]',
  'e': '[èéêë]',
  'i': '[ìíîï]',
  'o': '[òóôõö]',
  'u': '[ùúûü]',
  'c': 'ç',
  'n': 'ñ',
  'y': '[ýÿ]',
};
final _marcasCombinantes = RegExp(r'[\u0300-\u036f]');

String _normalizarNome(String nome) {
  var normalizado = nome.trim().toLowerCase().replaceAll(
    _marcasCombinantes,
    '',
  );
  for (final MapEntry(key: letra, value: acentos) in _acentosBusca.entries) {
    normalizado = normalizado.replaceAll(RegExp(acentos), letra);
  }
  return normalizado;
}

/// Card de exibição da planta cadastrada na listagem com seletor de fase.
class _PlantGridCard extends StatelessWidget {
  const _PlantGridCard({
    super.key,
    required this.planta,
    required this.hortalica,
    required this.catalogoController,
    required this.onTap,
  });

  final Planta planta;
  final HortalicaCatalogo? hortalica;
  final CatalogoController catalogoController;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final catalogoId = hortalica?.id;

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
                imageUrl: hortalica?.imageUrl,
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
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                  ),
                  _HealthPill(estado: planta.estado),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${_diasDeCultivo(planta)} dias de cultivo',
                style: const TextStyle(color: Color(0xFF78847C), fontSize: 12),
              ),
              if (catalogoId != null) ...[
                const SizedBox(height: 10),
                DropdownButtonFormField<FaseCrescimento>(
                  initialValue: catalogoController.fase(catalogoId),
                  decoration: const InputDecoration(
                    labelText: 'Fase de crescimento',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: FaseCrescimento.semeadura, child: Text('Semeadura')),
                    DropdownMenuItem(value: FaseCrescimento.vegetativo, child: Text('Vegetativo')),
                    DropdownMenuItem(value: FaseCrescimento.floracao, child: Text('Floração')),
                    DropdownMenuItem(value: FaseCrescimento.frutificacao, child: Text('Frutificação')),
                  ],
                  onChanged: (fase) {
                    if (fase != null) {
                      catalogoController.marcarFase(catalogoId, fase);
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

/// Diálogo modal de cadastro manual de nova planta.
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
    final form = _formulario.currentState!;
    if (!form.validate()) return;
    form.save();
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
            validator: (valor) => (valor ?? '').trim().isEmpty ? 'Informe o nome da planta.' : null,
            onSaved: (valor) => _nome = valor!.trim(),
          ),
          TextFormField(
            decoration: const InputDecoration(labelText: 'Nome científico (opcional)'),
            onSaved: (valor) => _nomeCientifico = (valor ?? '').trim(),
            onFieldSubmitted: (_) => _salvar(),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
      FilledButton(onPressed: _salvar, child: const Text('Adicionar')),
    ],
  );
}

/// Atalho para escolher uma hortaliça no catálogo do Início.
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
            Flexible(
              child: Text(
                'Adicionar hortaliça',
                style: TextStyle(fontWeight: FontWeight.w700, color: _sage),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

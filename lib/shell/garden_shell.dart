part of '../main.dart';

/// Tela principal contendo a barra de navegação inferior (BottomNavigationBar)
/// e o gerenciamento de troca de abas (Início, Plantas, Guia, Perfil).
class GardenShell extends StatefulWidget {
  const GardenShell({super.key});

  @override
  State<GardenShell> createState() => _GardenShellState();
}

class _GardenShellState extends State<GardenShell> {
  int _currentIndex = 0;
  final CatalogoController _catalogoController = CatalogoController();
  late final _jardineiro = Jardineiro(
    nome: 'Júlia Martins',
    email: 'julia@example.com',
  );
  late final _horta = _jardineiro.criarHorta('Sua horta');
  late final EspeciePlanta _especieGuia;
  Planta? _plantaEmDestaque;
  final _deficiencia = Deficiencia(
    nome: 'Possível falta de nitrogênio',
    sintomas: 'As folhas inferiores parecem mais claras que o normal.',
  );

  @override
  void dispose() {
    _catalogoController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final agora = DateTime.now();
    final hortalica = _catalogoController.hortalicaPorId('alface')!;
    final alface = _especieDoCatalogo(hortalica);
    _especieGuia = alface;
    alface
      ..recomendarGuia(
        GuiaCuidado(
          titulo: 'Como regar sem exagerar',
          conteudo: 'O solo conta quando está na hora de molhar.',
          categoria: TipoCuidado.rega,
        ),
      )
      ..recomendarGuia(
        GuiaCuidado(
          titulo: 'A luz certa para crescer',
          conteudo: 'Sol suave pela manhã deixa as folhas felizes.',
          categoria: TipoCuidado.luz,
        ),
      )
      ..recomendarGuia(
        GuiaCuidado(
          titulo: 'Folhas bonitas e verdes',
          conteudo: 'Identifique carências antes que elas avancem.',
          categoria: TipoCuidado.nutricao,
        ),
      );
    _plantar(
      apelido: 'Alface crespa',
      dataPlantio: DateTime(agora.year, agora.month, agora.day - 12),
      especie: alface,
    );
    _catalogoController.marcarEmCultivo(hortalica.id);
  }

  EspeciePlanta _especieDoCatalogo(HortalicaCatalogo hortalica) =>
      EspeciePlanta(
        nomePopular: hortalica.nome,
        nomeCientifico: hortalica.nomeCientifico,
        catalogoId: hortalica.id,
      );

  void _plantar({
    String? apelido,
    required DateTime dataPlantio,
    required EspeciePlanta especie,
  }) {
    final agora = DateTime.now();
    _plantaEmDestaque =
        _horta.plantar(
            apelido: apelido ?? especie.nomePopular,
            dataPlantio: dataPlantio,
            especie: especie,
          )
          ..agendarCuidado(TipoCuidado.rega, agora)
          ..agendarCuidado(TipoCuidado.luz, agora);
  }

  Future<void> _adicionarPlanta() async {
    final especie = await showDialog<EspeciePlanta>(
      context: context,
      builder: (_) => const _CadastroPlantaDialog(),
    );
    if (!mounted || especie == null) return;
    setState(() => _plantar(dataPlantio: DateTime.now(), especie: especie));
  }

  void _adicionarCatalogo(HortalicaCatalogo hortalica) {
    if (_catalogoController.estaEmCultivo(hortalica.id)) return;
    setState(() {
      _plantar(
        dataPlantio: DateTime.now(),
        especie: _especieDoCatalogo(hortalica),
      );
      _catalogoController.marcarEmCultivo(hortalica.id);
    });
  }

  Future<void> _abrirFichaCatalogo(HortalicaCatalogo hortalica) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FichaHortalicaPage(
          hortalica: hortalica,
          controller: _catalogoController,
          onCultivar: _adicionarCatalogo,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  void _atualizarCuidado(TarefaCuidado tarefa, bool concluida) {
    if (concluida) {
      tarefa.concluir(DateTime.now());
    } else {
      tarefa.reabrir();
    }
    if (!mounted) return;
    setState(() {
      _plantaEmDestaque = tarefa.planta;
    });
  }

  // Navega para a página de escaneamento de folhas/plantas
  Future<void> _openScanner(Planta planta) async {
    if (!planta.podeEscanear) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registre o tratamento antes de reavaliar.'),
        ),
      );
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ScannerPage(planta: planta, deficiencia: _deficiencia),
      ),
    );
    if (mounted) setState(() {});
  }

  // Navega para os detalhes da planta com callback para atualizar o estado de rega
  Future<void> _openPlant(Planta planta) async {
    _plantaEmDestaque = planta;
    final rega = planta.tarefas.firstWhere(
      (tarefa) => tarefa.tipo == TipoCuidado.rega,
    );
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ListenableBuilder(
          listenable: _catalogoController,
          builder: (_, _) => PlantDetailPage(
            planta: planta,
            rega: rega,
            onWaterChanged: (concluida) => _atualizarCuidado(rega, concluida),
            hortalica: _catalogoController.hortalicaPorId(
              planta.especie.catalogoId,
            ),
          ),
        ),
      ),
    );
    if (mounted) {
      final catalogoId = planta.especie.catalogoId;
      if (catalogoId != null && planta.estado == EstadoPlanta.arquivada) {
        _catalogoController.arquivarCultivo(catalogoId);
      }
      setState(() {});
    }
  }

  void _selecionarAba(int index) => setState(() => _currentIndex = index);

  Widget _inicioComPlanta(Planta planta) {
    final rega = planta.tarefas.firstWhere((t) => t.tipo == TipoCuidado.rega);
    final luz = planta.tarefas.firstWhere((t) => t.tipo == TipoCuidado.luz);
    return HomePage(
      planta: planta,
      watered: rega.status == StatusTarefa.concluida,
      onOpenPlant: () => _openPlant(planta),
      onOpenPlants: () => _selecionarAba(1),
      onScan: () => _openScanner(planta),
      onWater: () =>
          _atualizarCuidado(rega, rega.status == StatusTarefa.pendente),
      luzConcluida: luz.status == StatusTarefa.concluida,
      onLight: () =>
          _atualizarCuidado(luz, luz.status == StatusTarefa.pendente),
      catalogoController: _catalogoController,
      onOpenCatalog: _abrirFichaCatalogo,
    );
  }

  @override
  Widget build(BuildContext context) {
    final plantas = _horta.plantasAtivas.toList();
    final planta = plantas.contains(_plantaEmDestaque)
        ? _plantaEmDestaque
        : plantas.lastOrNull;
    final pages = [
      if (planta != null)
        _inicioComPlanta(planta)
      else
        ListView(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 110),
          children: [
            const Text('Nenhuma planta no cultivo ativo.'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _adicionarPlanta,
              child: const Text('Adicionar planta'),
            ),
            const SizedBox(height: 28),
            SecaoCatalogoHortalicas(
              controller: _catalogoController,
              onOpen: _abrirFichaCatalogo,
            ),
          ],
        ),
      PlantsPage(
        plantas: plantas,
        onOpenPlant: _openPlant,
        onOpenHome: () => _selecionarAba(0),
        onAddCustomPlant: _adicionarPlanta,
        catalogoController: _catalogoController,
        onCultivarCatalogo: _adicionarCatalogo,
        onOpenCatalogo: _abrirFichaCatalogo,
      ),
      CareGuidePage(especie: _especieGuia),
      ProfilePage(jardineiro: _jardineiro, plantasAtivas: plantas.length),
    ];

    return Scaffold(
      body: SafeArea(child: pages[_currentIndex]),
      // Botão flutuante centralizado na barra de navegação (Scanner)
      floatingActionButton: planta != null
          ? FloatingActionButton(
              heroTag: 'scanner',
              onPressed: () => _openScanner(planta),
              elevation: 1,
              backgroundColor: _sage,
              foregroundColor: Colors.white,
              shape: const CircleBorder(),
              child: const Icon(Icons.document_scanner_outlined, size: 25),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _GardenNavigation(
        selectedIndex: _currentIndex,
        onSelected: _selecionarAba,
      ),
    );
  }
}

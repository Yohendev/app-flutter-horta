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
  final DiarioController _diarioController = DiarioController();
  final PreferenciasController _preferenciasController =
      PreferenciasController();
  final HortaStorageService _storageService = HortaStorageService();
  late final _jardineiro = Jardineiro(
    nome: 'Júlia Martins',
    email: 'julia@example.com',
  );
  late Horta _horta = _jardineiro.criarHorta('Sua horta');
  Planta? _plantaEmDestaque;
  final _deficiencia = Deficiencia(
    nome: 'Possível falta de nitrogênio',
    sintomas: 'As folhas inferiores parecem mais claras que o normal.',
  );

  @override
  void dispose() {
    _catalogoController.removeListener(_persistirEstado);
    _diarioController.removeListener(_persistirEstado);
    _preferenciasController.removeListener(_persistirEstado);
    _catalogoController.dispose();
    _diarioController.dispose();
    _preferenciasController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final agora = DateTime.now();
    final hortalica = _catalogoController.hortalicaPorId('alface')!;
    final alface = _especieDoCatalogo(hortalica);
    _plantar(
      apelido: 'Alface crespa',
      dataPlantio: DateTime(agora.year, agora.month, agora.day - 12),
      especie: alface,
    );
    _catalogoController.marcarEmCultivo(hortalica.id);
    if (_plantaEmDestaque != null) {
      _diarioController.inicializarExemplosSeVazio(_plantaEmDestaque!);
    }
    _catalogoController.addListener(_persistirEstado);
    _diarioController.addListener(_persistirEstado);
    _preferenciasController.addListener(_persistirEstado);
    _hidratarEstadoSalvo();
  }

  Future<void> _hidratarEstadoSalvo() async {
    final salvo = await _storageService.carregarLocal();
    if (!mounted || salvo == null) return;
    _aplicarBackup(salvo);
  }

  String _criarJsonBackup() => _storageService.montarBackupJson(
    plantasAtivas: _horta.plantasAtivas.toList(),
    diario: _diarioController,
    preferencias: _preferenciasController,
    favoritos: _catalogoController.exportarFavoritos(),
    fases: _catalogoController.exportarFases(),
  );

  void _persistirEstado() {
    _storageService.salvarLocal(_criarJsonBackup());
  }

  bool _restaurarDeJson(String raw) {
    final payload = _storageService.decodificarBackupJson(raw);
    if (payload == null) return false;
    _aplicarBackup(payload);
    _persistirEstado();
    return true;
  }

  void _aplicarBackup(HortaBackupPayload payload) {
    final novaHorta = _jardineiro.criarHorta(
      payload.preferencias['nomeHorta'] as String? ?? 'Sua horta',
    );
    final emCultivoIds = <String>{};
    Planta? destaque;
    final agora = DateTime.now();

    for (final snap in payload.plantas) {
      final especie = EspeciePlanta(
        nomePopular: snap.nomePopular,
        nomeCientifico: snap.nomeCientifico,
        catalogoId: snap.catalogoId,
      );
      final planta = novaHorta.plantar(
        apelido: snap.apelido,
        dataPlantio: snap.dataPlantio,
        especie: especie,
      );
      final rega = planta.agendarCuidado(TipoCuidado.rega, agora);
      final luz = planta.agendarCuidado(TipoCuidado.luz, agora);
      if (snap.regada) rega.concluir(agora);
      if (snap.luzConcluida) luz.concluir(agora);
      if (snap.catalogoId != null) emCultivoIds.add(snap.catalogoId!);
      destaque = planta;
    }

    _preferenciasController.aplicarJson(payload.preferencias);
    _diarioController.substituirTodos(payload.registrosDiario);
    _catalogoController.restaurarEstado(
      emCultivo: emCultivoIds,
      favoritos: payload.favoritos,
      fases: payload.fases,
    );
    setState(() {
      _horta = novaHorta;
      _plantaEmDestaque = destaque;
    });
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
    _persistirEstado();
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
    _persistirEstado();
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
      final agora = DateTime.now();
      tarefa.concluir(agora);
      if (tarefa.tipo == TipoCuidado.rega) {
        _diarioController.adicionar(
          plantaId: tarefa.planta.id,
          plantaNome: tarefa.planta.apelido,
          tipo: TipoRegistroDiario.rega,
          data: agora,
          notas: 'Rega concluída pelo painel de cuidados.',
        );
      }
    } else {
      tarefa.reabrir();
    }
    if (!mounted) return;
    setState(() {
      _plantaEmDestaque = tarefa.planta;
    });
    _persistirEstado();
  }

  Future<void> _abrirCalendario({Planta? planta}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CalendarPage(
          plantas: _horta.plantasAtivas.toList(),
          diarioController: _diarioController,
          catalogoController: _catalogoController,
          plantaInicial: planta,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  int get _pendenciasRega => _horta.plantasAtivas
      .where(
        (p) => p.tarefas.any(
          (t) =>
              t.tipo == TipoCuidado.rega && t.status == StatusTarefa.pendente,
        ),
      )
      .length;

  void _regarPlanta(Planta planta) {
    final rega = planta.tarefas.firstWhere(
      (t) => t.tipo == TipoCuidado.rega,
    );
    _atualizarCuidado(rega, true);
  }

  void _regarTodasPendentes() {
    for (final planta in _horta.plantasAtivas) {
      for (final tarefa in planta.tarefas) {
        if (tarefa.tipo == TipoCuidado.rega &&
            tarefa.status == StatusTarefa.pendente) {
          _atualizarCuidado(tarefa, true);
        }
      }
    }
  }

  Future<void> _abrirLembretes() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CentralLembretesSheet(
        plantasPendentes: _horta.plantasAtivas.toList(),
        preferencias: _preferenciasController,
        onRegarPlanta: _regarPlanta,
        onRegarTodas: _regarTodasPendentes,
        onAbrirCalendario: _abrirCalendario,
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _abrirCalculadora() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const CalculadoraBotanicaSheet(),
    );
  }

  Future<void> _abrirBackup() async {
    final restaurado = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BackupRestoreSheet(
        resumoPlantas: _horta.plantasAtivas.length,
        resumoDiario: _diarioController.registros.length,
        resumoFavoritos: _catalogoController.favoritos.length,
        onCriarBackupJson: _criarJsonBackup,
        onRestaurarJson: _restaurarDeJson,
      ),
    );
    if (restaurado == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Backup restaurado com sucesso!')),
      );
    }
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
    var doencasArtigos = <String>[];
    try {
      final conteudo = await ConteudoGuiaRepository().carregar();
      doencasArtigos = conteudo.categoriasDiagnostico
          .expand((cat) => cat.problemas)
          .map((p) => p.titulo)
          .toList();
    } catch (_) {}
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ScannerPage(
          planta: planta,
          deficiencia: _deficiencia,
          doencasArtigos: doencasArtigos,
          urlServidorIA: _preferenciasController.urlServidorIA,
        ),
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
            onOpenCalendar: () => _abrirCalendario(planta: planta),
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
      onOpenCalendar: _abrirCalendario,
      onOpenReminders: _abrirLembretes,
      pendenciasRega: _pendenciasRega,
      nomeUsuario: _preferenciasController.nomeJardineiro,
      nomeHorta: _preferenciasController.nomeHorta,
    );
  }

  int _maiorTempoCultivo(List<Planta> plantas) {
    var maior = 0;
    for (final p in plantas) {
      final dias = _diasDeCultivo(p);
      if (dias > maior) maior = dias;
    }
    return maior;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _preferenciasController,
      builder: (_, _) {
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
          const CareGuidePage(),
          ListenableBuilder(
            listenable: _diarioController,
            builder: (_, _) => ProfilePage(
              jardineiro: _jardineiro,
              plantasAtivas: plantas.length,
              diasCultivando: _maiorTempoCultivo(plantas),
              registrosDiario: _diarioController.registros.length,
              preferencias: _preferenciasController,
              onOpenCalendar: _abrirCalendario,
              onOpenReminders: _abrirLembretes,
              onOpenCalculator: _abrirCalculadora,
              onOpenBackup: _abrirBackup,
            ),
          ),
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
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
          bottomNavigationBar: _GardenNavigation(
            selectedIndex: _currentIndex,
            onSelected: _selecionarAba,
          ),
        );
      },
    );
  }
}

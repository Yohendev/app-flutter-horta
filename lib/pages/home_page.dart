part of '../main.dart';

/// Painel principal (Home) com cabeçalho, cultivo em destaque, tarefas do dia e catálogo.
class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.planta,
    required this.watered,
    required this.onOpenPlant,
    required this.onOpenPlants,
    required this.onScan,
    required this.onWater,
    required this.luzConcluida,
    required this.onLight,
    required this.catalogoController,
    required this.onOpenCatalog,
    this.onOpenCalendar,
    this.onOpenReminders,
    this.pendenciasRega = 0,
    this.nomeUsuario,
    this.nomeHorta,
  });

  final Planta planta;
  final bool watered;
  final VoidCallback onOpenPlant;
  final VoidCallback onOpenPlants;
  final VoidCallback onScan;
  final VoidCallback onWater;
  final bool luzConcluida;
  final VoidCallback onLight;
  final CatalogoController catalogoController;
  final AbrirFichaCatalogo onOpenCatalog;
  final VoidCallback? onOpenCalendar;
  final VoidCallback? onOpenReminders;
  final int pendenciasRega;
  final String? nomeUsuario;
  final String? nomeHorta;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 110),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Row(
                children: [
                  const CircleAvatar(
                    radius: 22,
                    backgroundColor: _peach,
                    child: Icon(Icons.person_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bom dia, ${(nomeUsuario ?? planta.horta.jardineiro.nome).split(' ').first}',
                          style: const TextStyle(fontSize: 13, color: Color(0xFF627168)),
                        ),
                        Text(
                          nomeHorta ?? planta.horta.nome,
                          style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      _RoundIconButton(
                        icon: Icons.notifications_none_rounded,
                        onTap: onOpenReminders ?? () {},
                      ),
                      if (pendenciasRega > 0)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: IgnorePointer(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 2,
                              ),
                              decoration: const BoxDecoration(
                                color: _coral,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                pendenciasRega > 9 ? '9+' : '$pendenciasRega',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 25),
              const _WelcomeCard(),
              const SizedBox(height: 28),
              _SectionHeader(title: 'Meu cultivo', action: 'Ver tudo', onAction: onOpenPlants),
              const SizedBox(height: 14),
              ListenableBuilder(
                listenable: catalogoController,
                builder: (_, _) => _PlantOverviewCard(
                  planta: planta,
                  hortalica: catalogoController.hortalicaPorId(
                    planta.especie.catalogoId,
                  ),
                  watered: watered,
                  luzConcluida: luzConcluida,
                  onTap: onOpenPlant,
                ),
              ),
              const SizedBox(height: 25),
              _SectionHeader(
                title: 'Cuidados de hoje',
                action: 'Calendário',
                onAction: onOpenCalendar ?? () {},
              ),
              const SizedBox(height: 13),
              _CareTask(
                done: watered,
                icon: Icons.water_drop_outlined,
                iconColor: const Color(0xFF5BA9D8),
                title: watered ? 'Planta regada' : 'Precisa ser regada',
                subtitle: watered ? 'Rega registrada' : 'Rega pendente',
                trailing: Switch.adaptive(
                  value: watered,
                  activeThumbColor: _sage,
                  onChanged: (_) => onWater(),
                ),
              ),
              const SizedBox(height: 10),
              _CareTask(
                done: luzConcluida,
                icon: Icons.wb_sunny_outlined,
                iconColor: const Color(0xFFE8AC31),
                title: 'Checar a luz',
                subtitle: luzConcluida
                    ? 'Cuidado concluído'
                    : 'Cuidado pendente',
                trailing: IconButton(
                  tooltip: luzConcluida ? 'Reabrir cuidado de luz' : 'Concluir cuidado de luz',
                  onPressed: onLight,
                  icon: Icon(luzConcluida ? Icons.check_circle : Icons.circle_outlined),
                ),
              ),
              const SizedBox(height: 25),
              _ScanCallout(onTap: onScan),
              const SizedBox(height: 28),
              SecaoCatalogoHortalicas(controller: catalogoController, onOpen: onOpenCatalog),
            ]),
          ),
        ),
      ],
    );
  }
}

/// Card de boas-vindas com mensagem motivacional e arte vetorial.
class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard();

  @override
  Widget build(BuildContext context) => Container(
    height: 168,
    decoration: BoxDecoration(color: _yellow, borderRadius: BorderRadius.circular(28)),
    child: const Stack(
      children: [
        Positioned(
          right: -10,
          bottom: -13,
          child: Opacity(
            opacity: .88,
            child: _PlantArtwork(size: 175, potColor: Color(0xFFCD745B)),
          ),
        ),
        Positioned(
          left: 22,
          top: 23,
          right: 105,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sua horta está\nflorescendo!',
                style: TextStyle(fontSize: 22, height: 1.1, fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 10),
              Text(
                'Um pouco de cuidado todos os dias.',
                style: TextStyle(fontSize: 12, height: 1.25, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Card de resumo da planta ativa na Home.
class _PlantOverviewCard extends StatelessWidget {
  const _PlantOverviewCard({
    required this.planta,
    required this.hortalica,
    required this.watered,
    required this.luzConcluida,
    required this.onTap,
  });

  final Planta planta;
  final HortalicaCatalogo? hortalica;
  final bool watered;
  final bool luzConcluida;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(23),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(23),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Row(
          children: [
            SizedBox(
              width: 87,
              child: CatalogImage(
                imageUrl: hortalica?.imageUrl,
                height: 94,
                iconSize: 38,
                borderRadius: 17,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    planta.apelido,
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Plantada há ${_diasDeCultivo(planta)} dias',
                    style: const TextStyle(color: Color(0xFF77847B), fontSize: 12),
                  ),
                  const SizedBox(height: 13),
                  Wrap(
                    spacing: 7,
                    runSpacing: 4,
                    children: [
                      _TinyTag(
                        icon: Icons.water_drop_outlined,
                        text: watered ? 'Rega registrada' : 'Rega pendente',
                      ),
                      _TinyTag(
                        icon: Icons.wb_sunny_outlined,
                        text: luzConcluida ? 'Luz conferida' : 'Checar a luz',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: _sage),
          ],
        ),
      ),
    ),
  );
}

/// Callout (Banner) de destaque para incentivar o uso do scanner.
class _ScanCallout extends StatelessWidget {
  const _ScanCallout({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    borderRadius: BorderRadius.circular(23),
    color: _coral,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(23),
      child: const Padding(
        padding: EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: Colors.white,
              child: Icon(Icons.document_scanner_outlined, color: _coral),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Não sabe o que ela tem?',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                  SizedBox(height: 3),
                  Text('Escaneie uma folha e descubra.', style: TextStyle(fontSize: 12)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_rounded),
          ],
        ),
      ),
    ),
  );
}

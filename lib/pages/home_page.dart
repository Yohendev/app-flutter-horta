part of '../main.dart';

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

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 110),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // CABEÇALHO COM PERFIL DO USUÁRIO E NOTIFICAÇÕES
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
                          'Bom dia, ${planta.horta.jardineiro.nome.split(' ').first}',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF627168),
                          ),
                        ),
                        Text(
                          planta.horta.nome,
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _RoundIconButton(
                    icon: Icons.notifications_none_rounded,
                    onTap: () {},
                  ),
                ],
              ),
              const SizedBox(height: 25),
              const _WelcomeCard(), // Banner amarelo de boas-vindas
              const SizedBox(height: 28),
              _SectionHeader(
                title: 'Meu cultivo',
                action: 'Ver tudo',
                onAction: onOpenPlants,
              ),
              const SizedBox(height: 14),
              _PlantOverviewCard(planta: planta, onTap: onOpenPlant),
              const SizedBox(height: 25),
              _SectionHeader(
                title: 'Cuidados de hoje',
                action: 'Calendário',
                onAction: () {},
              ),

              // TAREFA INTERATIVA DE REGAR, A BOLINHA DE ATIVAR E DESATIVAR
              const SizedBox(height: 13),
              _CareTask(
                done: watered,
                icon: Icons.water_drop_outlined,
                iconColor: const Color(0xFF5BA9D8),
                title: watered ? 'Planta regada' : 'Precisa ser regada',
                subtitle: watered
                    ? 'Tudo certo por hoje'
                    : 'Solo levemente seco',
                trailing: Switch.adaptive(
                  value: watered,
                  activeThumbColor: _sage,
                  onChanged: (valor) => onWater(),
                ),
              ),

              const SizedBox(height: 10),
              _CareTask(
                done: luzConcluida,
                icon: Icons.wb_sunny_outlined,
                iconColor: Color(0xFFE8AC31),
                title: 'Checar a luz',
                subtitle: 'Deixe receber sol da manhã',
                trailing: IconButton(
                  tooltip: luzConcluida
                      ? 'Reabrir cuidado de luz'
                      : 'Concluir cuidado de luz',
                  onPressed: onLight,
                  icon: Icon(
                    luzConcluida ? Icons.check_circle : Icons.circle_outlined,
                  ),
                ),
              ),

              // ATALHO PARA ESCANEAMENTO
              const SizedBox(height: 25),
              _ScanCallout(onTap: onScan),
              const SizedBox(height: 28),
              SecaoCatalogoHortalicas(
                controller: catalogoController,
                onOpen: onOpenCatalog,
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

/// Card de destaque principal na Home com fundo _yellow.
class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 168,
      decoration: BoxDecoration(
        color: _yellow,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10,
            bottom: -13,
            child: Opacity(
              opacity: .88,
              child: _PlantArtwork(
                size: 175,
                potColor: const Color(0xFFCD745B),
              ),
            ),
          ),
          const Positioned(
            left: 22,
            top: 23,
            right: 105,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sua horta está\nflorescendo!',
                  style: TextStyle(
                    fontSize: 22,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Um pouco de cuidado todos os dias.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.25,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Card de resumo da planta ativa na Home.
class _PlantOverviewCard extends StatelessWidget {
  const _PlantOverviewCard({required this.planta, required this.onTap});
  final Planta planta;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(23),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(23),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              Container(
                width: 87,
                height: 94,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F0E0),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: const _PlantArtwork(size: 82, potColor: _peach),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      planta.apelido,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Plantada há ${_diasDeCultivo(planta)} dias',
                      style: TextStyle(color: Color(0xFF77847B), fontSize: 12),
                    ),
                    SizedBox(height: 13),
                    Row(
                      children: [
                        _TinyTag(
                          icon: Icons.water_drop_outlined,
                          text: 'Bem regada',
                        ),
                        SizedBox(width: 7),
                        _TinyTag(icon: Icons.wb_sunny_outlined, text: 'Sol'),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: _sage,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Etiqueta compacta utilizada para tags informativas (ex: status de rega/sol).
class _TinyTag extends StatelessWidget {
  const _TinyTag({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5EE),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: _sage),
          const SizedBox(width: 3),
          Text(
            text,
            style: const TextStyle(
              fontSize: 9,
              color: _ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Componente de tarefa diária (permite concluir ou interagir com o cuidado).
class _CareTask extends StatelessWidget {
  const _CareTask({
    required this.done,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final bool done;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: .13),
              shape: BoxShape.circle,
            ),
            child: Icon(
              done ? Icons.check_rounded : icon,
              color: done ? _sage : iconColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    decoration: done ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF78847C),
                  ),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

/// Callout (Banner) de destaque para incentivar o uso do scanner de diagnóstico.
class _ScanCallout extends StatelessWidget {
  const _ScanCallout({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(23),
      color: _coral,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(23),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.document_scanner_outlined,
                  color: _coral,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Não sabe o que ela tem?',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Escaneie uma folha e descubra.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

int _diasDeCultivo(Planta planta) {
  final hoje = DateTime.now();
  final plantio = planta.dataPlantio;
  return DateTime.utc(
    hoje.year,
    hoje.month,
    hoje.day,
  ).difference(DateTime.utc(plantio.year, plantio.month, plantio.day)).inDays;
}

/// Página de listagem de plantas do usuário e itens salvos na lista de desejos.

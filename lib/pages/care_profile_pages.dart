part of '../main.dart';

class CareGuidePage extends StatelessWidget {
  const CareGuidePage({super.key, required this.especie});
  final EspeciePlanta especie;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 110),
      children: [
        const Text(
          'Guia de cuidados',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 5),
        const Text(
          'Aprenda a cultivar com confiança.',
          style: TextStyle(color: Color(0xFF718078)),
        ),
        const SizedBox(height: 23),
        const _TipHero(), // Dica em destaque da semana
        const SizedBox(height: 26),
        const Text(
          'Guias de cuidado',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 13),
        for (final (index, guia) in especie.guias.indexed) ...[
          if (index > 0) const SizedBox(height: 11),
          _GuideTile(
            number: '${index + 1}'.padLeft(2, '0'),
            color: switch (guia.categoria) {
              TipoCuidado.rega => _yellow,
              TipoCuidado.luz => _peach,
              TipoCuidado.nutricao => _sage,
            },
            icon: switch (guia.categoria) {
              TipoCuidado.rega => Icons.water_drop_outlined,
              TipoCuidado.luz => Icons.wb_sunny_outlined,
              TipoCuidado.nutricao => Icons.eco_outlined,
            },
            title: guia.titulo,
            subtitle: guia.conteudo,
          ),
        ],
      ],
    );
  }
}

/// Card principal com gradiente para a Dica da Semana.
class _TipHero extends StatelessWidget {
  const _TipHero();
  @override
  Widget build(BuildContext context) => Container(
    height: 185,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(27),
      gradient: const LinearGradient(
        colors: [Color(0xFF54754F), Color(0xFF8FBA78)],
      ),
    ),
    child: Stack(
      children: [
        const Positioned(
          top: 0,
          left: 0,
          right: 100,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dica da semana',
                style: TextStyle(
                  color: Color(0xFFE9F3E1),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 7),
              Text(
                'Colha as folhas externas primeiro.',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                  height: 1.12,
                ),
              ),
            ],
          ),
        ),
        const Positioned(
          right: -5,
          bottom: -7,
          child: _PlantArtwork(size: 136, potColor: Color(0xFFDD926A)),
        ),
        Positioned(
          left: 0,
          bottom: 0,
          child: TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              padding: EdgeInsets.zero,
            ),
            onPressed: () {},
            icon: const Icon(Icons.play_circle_outline_rounded, size: 19),
            label: const Text(
              'Ver vídeo',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Bloco de guia numerado para tutoriais rápidos.
class _GuideTile extends StatelessWidget {
  const _GuideTile({
    required this.number,
    required this.color,
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  final String number;
  final Color color;
  final IconData icon;
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(19),
    ),
    child: Row(
      children: [
        Container(
          width: 52,
          height: 57,
          decoration: BoxDecoration(
            color: color.withValues(alpha: .35),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(
            icon,
            color: color == _sage ? const Color(0xFF548744) : _ink,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF77847C),
                ),
              ),
            ],
          ),
        ),
        Text(
          number,
          style: TextStyle(
            color: color == _yellow ? const Color(0xFFE4B810) : color,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}

// PÁGINA DE PERFIL DO USUÁRIO com estatísticas de cultivo e opções de ajuste.
class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    required this.jardineiro,
    required this.plantasAtivas,
  });
  final Jardineiro jardineiro;
  final int plantasAtivas;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(22, 25, 22, 110),
    children: [
      const Center(
        child: CircleAvatar(
          radius: 43,
          backgroundColor: _peach,
          child: Icon(Icons.person_rounded, color: Colors.white, size: 45),
        ),
      ),
      const SizedBox(height: 12),
      Center(
        child: Text(
          jardineiro.nome,
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
        ),
      ),
      const SizedBox(height: 4),
      const Center(
        child: Text(
          'Jardineira iniciante',
          style: TextStyle(color: Color(0xFF718078)),
        ),
      ),
      const SizedBox(height: 31),
      _ProfileStatRow(plantasAtivas: plantasAtivas),
      const SizedBox(height: 28),
      const Text(
        'Preferências',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 10),
      const _ProfileOption(
        icon: Icons.notifications_none_rounded,
        label: 'Lembretes de cuidado',
      ),
      const _ProfileOption(
        icon: Icons.calendar_month_outlined,
        label: 'Meu calendário',
      ),
      const _ProfileOption(
        icon: Icons.settings_outlined,
        label: 'Configurações',
      ),
    ],
  );
}

/// Linha de estatísticas do perfil (Plantas, Dias cultivando, Guias lidos).
class _ProfileStatRow extends StatelessWidget {
  const _ProfileStatRow({required this.plantasAtivas});
  final int plantasAtivas;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 17),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _Stat(value: '$plantasAtivas', label: 'Plantas ativas'),
        const _Stat(value: '12', label: 'Dias cultivando'),
        const _Stat(value: '3', label: 'Guias lidos'),
      ],
    ),
  );
}

/// Widget auxiliar para exibir uma estatística individual no perfil.
class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        value,
        style: const TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.w800,
          color: _sage,
        ),
      ),
      Text(
        label,
        style: const TextStyle(fontSize: 10, color: Color(0xFF718078)),
      ),
    ],
  );
}

/// Opção individual de menu nas configurações de perfil.
class _ProfileOption extends StatelessWidget {
  const _ProfileOption({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 9),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
    ),
    child: Row(
      children: [
        Icon(icon, color: _sage),
        const SizedBox(width: 13),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        const Icon(Icons.chevron_right_rounded, color: Color(0xFF9BA49D)),
      ],
    ),
  );
}

/// Página de Detalhes da Planta selecionada.

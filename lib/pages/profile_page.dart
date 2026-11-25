part of '../main.dart';

/// Página de Perfil do Jardineiro com estatísticas e preferências de cultivo.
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
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
        ),
      ),
      const SizedBox(height: 4),
      const Center(
        child: Text('Jardineira iniciante', style: TextStyle(color: Color(0xFF718078))),
      ),
      const SizedBox(height: 31),
      _ProfileStatRow(plantasAtivas: plantasAtivas),
      const SizedBox(height: 28),
      const Text(
        'Preferências',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 10),
      const _ProfileOption(icon: Icons.notifications_none_rounded, label: 'Lembretes de cuidado'),
      const _ProfileOption(icon: Icons.calendar_month_outlined, label: 'Meu calendário'),
      const _ProfileOption(icon: Icons.settings_outlined, label: 'Configurações'),
    ],
  );
}

/// Linha de estatísticas do perfil.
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

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        value,
        style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: _sage),
      ),
      Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF718078))),
    ],
  );
}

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
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
        const Icon(Icons.chevron_right_rounded, color: Color(0xFF9BA49D)),
      ],
    ),
  );
}

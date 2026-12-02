part of '../main.dart';

/// Página de Perfil do Jardineiro com estatísticas reais, preferências e ferramentas.
class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    required this.jardineiro,
    required this.plantasAtivas,
    required this.diasCultivando,
    required this.registrosDiario,
    required this.preferencias,
    this.onOpenCalendar,
    this.onOpenReminders,
    this.onOpenCalculator,
    this.onOpenBackup,
  });

  final Jardineiro jardineiro;
  final int plantasAtivas;
  final int diasCultivando;
  final int registrosDiario;
  final PreferenciasController preferencias;
  final VoidCallback? onOpenCalendar;
  final VoidCallback? onOpenReminders;
  final VoidCallback? onOpenCalculator;
  final VoidCallback? onOpenBackup;

  Future<void> _abrirConfiguracoes(BuildContext context) async {
    var nome = preferencias.nomeJardineiro;
    var horta = preferencias.nomeHorta;
    var local = preferencias.localCultivo;
    var urlIA = preferencias.urlServidorIA;
    var nivel = preferencias.nivelExperiencia;
    const niveis = [
      'Jardineira iniciante',
      'Jardineiro iniciante',
      'Cultivador dedicado',
      'Mestre botânico',
    ];
    if (!niveis.contains(nivel)) nivel = niveis.first;

    final salvar = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _canvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            22,
            16,
            22,
            MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD5DDD4),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Configurações do perfil',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  initialValue: nome,
                  onChanged: (v) => nome = v,
                  decoration: InputDecoration(
                    labelText: 'Nome do jardineiro',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: horta,
                  onChanged: (v) => horta = v,
                  decoration: InputDecoration(
                    labelText: 'Nome da horta',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: local,
                  onChanged: (v) => local = v,
                  decoration: InputDecoration(
                    labelText: 'Local de cultivo',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: nivel,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Nível de experiência',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: niveis
                      .map((n) => DropdownMenuItem(value: n, child: Text(n)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => nivel = v);
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: urlIA,
                  keyboardType: TextInputType.url,
                  onChanged: (v) => urlIA = v,
                  decoration: InputDecoration(
                    labelText: 'URL do servidor de IA',
                    hintText: 'https://horta-ia-api.onrender.com',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: _sage,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () => Navigator.pop(sheetContext, true),
                    child: const Text(
                      'Salvar alterações',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (salvar == true) {
      preferencias.atualizarPerfil(
        nomeJardineiro: nome,
        nomeHorta: horta,
        localCultivo: local,
        nivelExperiencia: nivel,
        urlServidorIA: urlIA,
      );
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: preferencias,
    builder: (context, _) => ListView(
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
            preferencias.nomeJardineiro,
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: Text(
            '${preferencias.nivelExperiencia} · ${preferencias.localCultivo}',
            style: const TextStyle(color: Color(0xFF718078), fontSize: 13),
          ),
        ),
        const SizedBox(height: 28),
        _ProfileStatRow(
          plantasAtivas: plantasAtivas,
          diasCultivando: diasCultivando,
          registrosDiario: registrosDiario,
        ),
        const SizedBox(height: 28),
        const Text(
          'Preferências e ferramentas',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        _ProfileOption(
          icon: Icons.notifications_none_rounded,
          label: 'Lembretes de cuidado',
          onTap: onOpenReminders,
        ),
        _ProfileOption(
          icon: Icons.calendar_month_outlined,
          label: 'Meu calendário',
          onTap: onOpenCalendar,
        ),
        _ProfileOption(
          icon: Icons.calculate_outlined,
          label: 'Calculadora botânica',
          onTap: onOpenCalculator,
        ),
        _ProfileOption(
          icon: Icons.cloud_outlined,
          label: 'Backup e restauração',
          onTap: onOpenBackup,
        ),
        _ProfileOption(
          icon: Icons.settings_outlined,
          label: 'Configurações',
          onTap: () => _abrirConfiguracoes(context),
        ),
      ],
    ),
  );
}

/// Linha de estatísticas reais do perfil.
class _ProfileStatRow extends StatelessWidget {
  const _ProfileStatRow({
    required this.plantasAtivas,
    required this.diasCultivando,
    required this.registrosDiario,
  });

  final int plantasAtivas;
  final int diasCultivando;
  final int registrosDiario;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      children: [
        Expanded(child: _Stat(value: '$plantasAtivas', label: 'Plantas ativas')),
        Expanded(
          child: _Stat(value: '$diasCultivando', label: 'Dias cultivando'),
        ),
        Expanded(
          child: _Stat(value: '$registrosDiario', label: 'Registros no diário'),
        ),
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
        style: const TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.w800,
          color: _sage,
        ),
      ),
      Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 10, color: Color(0xFF718078)),
      ),
    ],
  );
}

class _ProfileOption extends StatelessWidget {
  const _ProfileOption({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
        ),
      ),
    ),
  );
}

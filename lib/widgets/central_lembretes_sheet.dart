import 'package:flutter/material.dart';

import '../controllers/preferencias_controller.dart';
import '../modelos_horta.dart';

const _sage = Color(0xFF97BA7F);
const _canvas = Color(0xFFF8F8F3);
const _ink = Color(0xFF23352B);

/// Modal inferior com pendências de rega do dia e configuração de lembretes.
class CentralLembretesSheet extends StatelessWidget {
  const CentralLembretesSheet({
    super.key,
    required this.plantasPendentes,
    required this.preferencias,
    required this.onRegarPlanta,
    required this.onRegarTodas,
    required this.onAbrirCalendario,
  });

  final List<Planta> plantasPendentes;
  final PreferenciasController preferencias;
  final ValueChanged<Planta> onRegarPlanta;
  final VoidCallback onRegarTodas;
  final VoidCallback onAbrirCalendario;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: preferencias,
      builder: (context, _) {
        final cfg = preferencias.lembretes;
        final pendentes = plantasPendentes
            .where(
              (p) => p.tarefas.any(
                (t) =>
                    t.tipo == TipoCuidado.rega &&
                    t.status == StatusTarefa.pendente,
              ),
            )
            .toList();

        return Container(
          decoration: const BoxDecoration(
            color: _canvas,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
          child: SafeArea(
            top: false,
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
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: const BoxDecoration(
                          color: _sage,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.notifications_active_outlined,
                          color: Colors.white,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Central de lembretes',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: _ink,
                              ),
                            ),
                            Text(
                              pendentes.isEmpty
                                  ? 'Tudo em dia por aqui!'
                                  : '${pendentes.length} '
                                        '${pendentes.length == 1 ? 'rega pendente' : 'regas pendentes'} hoje',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF627168),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Fechar lembretes',
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Tarefas de rega do dia',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (pendentes.length > 1)
                        TextButton(
                          onPressed: () {
                            onRegarTodas();
                            Navigator.pop(context);
                          },
                          child: const Text('Regar todas'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (pendentes.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF3E5),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            color: Color(0xFF56834B),
                            size: 28,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tudo regado por hoje!',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: _ink,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Suas plantas estão hidratadas e em dia.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF566B5D),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...pendentes.map(
                      (planta) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.water_drop_outlined,
                              color: Color(0xFF5BA9D8),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    planta.apelido,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    planta.especie.nomePopular,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF718078),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: _sage,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: () {
                                onRegarPlanta(planta);
                                Navigator.pop(context);
                              },
                              child: const Text(
                                'Regar',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                  const Text(
                    'Horários e tipos de alerta',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        SwitchListTile.adaptive(
                          title: Text(
                            'Lembrete matinal (${cfg.horarioManha})',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          subtitle: const Text(
                            'Ideal para checar rega e luz solar',
                            style: TextStyle(fontSize: 12),
                          ),
                          value: cfg.manhaAtivo,
                          activeThumbColor: _sage,
                          onChanged: (v) => preferencias.atualizarLembretes(
                            cfg.copyWith(manhaAtivo: v),
                          ),
                        ),
                        const Divider(height: 1),
                        SwitchListTile.adaptive(
                          title: Text(
                            'Lembrete vespertino (${cfg.horarioTarde})',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          subtitle: const Text(
                            'Revisão do solo no fim da tarde',
                            style: TextStyle(fontSize: 12),
                          ),
                          value: cfg.tardeAtivo,
                          activeThumbColor: _sage,
                          onChanged: (v) => preferencias.atualizarLembretes(
                            cfg.copyWith(tardeAtivo: v),
                          ),
                        ),
                        const Divider(height: 1),
                        SwitchListTile.adaptive(
                          title: const Text(
                            'Alertas de adubação',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          value: cfg.alertaAdubacao,
                          activeThumbColor: _sage,
                          onChanged: (v) => preferencias.atualizarLembretes(
                            cfg.copyWith(alertaAdubacao: v),
                          ),
                        ),
                        const Divider(height: 1),
                        SwitchListTile.adaptive(
                          title: const Text(
                            'Alertas de previsão de colheita',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          value: cfg.alertaColheita,
                          activeThumbColor: _sage,
                          onChanged: (v) => preferencias.atualizarLembretes(
                            cfg.copyWith(alertaColheita: v),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _ink,
                        side: const BorderSide(color: _sage),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        onAbrirCalendario();
                      },
                      icon: const Icon(
                        Icons.calendar_month_outlined,
                        color: _sage,
                      ),
                      label: const Text(
                        'Abrir calendário de cuidados',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

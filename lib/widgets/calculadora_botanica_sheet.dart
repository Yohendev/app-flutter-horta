import 'dart:math' as math;

import 'package:flutter/material.dart';

const _sage = Color(0xFF97BA7F);
const _yellow = Color(0xFFFFE04E);
const _canvas = Color(0xFFF8F8F3);
const _ink = Color(0xFF23352B);

/// Modal com Calculadora Botânica: Volume de Vaso/Substrato e Adubação Orgânica.
class CalculadoraBotanicaSheet extends StatefulWidget {
  const CalculadoraBotanicaSheet({super.key});

  @override
  State<CalculadoraBotanicaSheet> createState() =>
      _CalculadoraBotanicaSheetState();
}

class _CalculadoraBotanicaSheetState extends State<CalculadoraBotanicaSheet> {
  int _aba = 0; // 0 = Vaso, 1 = Adubação
  bool _redondo = true;

  double _diametroTopo = 25;
  double _diametroBase = 18;
  double _altura = 25;
  double _comprimento = 50;
  double _largura = 20;
  double _litrosAdubacao = 10;

  double get _volumeTotalLitros {
    if (_redondo) {
      final r1 = _diametroTopo / 2;
      final r2 = _diametroBase > 0 ? _diametroBase / 2 : r1;
      final cm3 = (math.pi * _altura / 3) * (r1 * r1 + r1 * r2 + r2 * r2);
      return cm3 / 1000;
    }
    return (_comprimento * _largura * _altura) / 1000;
  }

  double get _volumeDrenagem => _volumeTotalLitros * 0.12;
  double get _volumeSubstrato => _volumeTotalLitros * 0.88;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: _canvas,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
        22,
        14,
        22,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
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
                  const Expanded(
                    child: Text(
                      'Calculadora botânica',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: _ink,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Fechar calculadora',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(
                    value: 0,
                    label: Text('Volume de vaso'),
                    icon: Icon(Icons.straighten_rounded, size: 17),
                  ),
                  ButtonSegment(
                    value: 1,
                    label: Text('Adubação'),
                    icon: Icon(Icons.spa_outlined, size: 17),
                  ),
                ],
                selected: {_aba},
                onSelectionChanged: (sel) => setState(() => _aba = sel.first),
              ),
              const SizedBox(height: 16),
              if (_aba == 0) _buildAbaVaso() else _buildAbaAdubacao(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAbaVaso() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Vaso redondo'),
              selected: _redondo,
              selectedColor: const Color(0xFFEAF3E5),
              onSelected: (_) => setState(() => _redondo = true),
            ),
            ChoiceChip(
              label: const Text('Jardineira'),
              selected: !_redondo,
              selectedColor: const Color(0xFFEAF3E5),
              onSelected: (_) => setState(() => _redondo = false),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_redondo) ...[
          _sliderMedida(
            'Diâmetro superior',
            _diametroTopo,
            10,
            60,
            (v) => setState(() => _diametroTopo = v),
          ),
          _sliderMedida(
            'Diâmetro da base',
            _diametroBase,
            8,
            50,
            (v) => setState(() => _diametroBase = v),
          ),
        ] else ...[
          _sliderMedida(
            'Comprimento',
            _comprimento,
            20,
            120,
            (v) => setState(() => _comprimento = v),
          ),
          _sliderMedida(
            'Largura',
            _largura,
            10,
            60,
            (v) => setState(() => _largura = v),
          ),
        ],
        _sliderMedida(
          'Altura',
          _altura,
          10,
          60,
          (v) => setState(() => _altura = v),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _yellow,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Volume total: ${_volumeTotalLitros.toStringAsFixed(1)} L',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Substrato útil (88%): ${_volumeSubstrato.toStringAsFixed(1)} L\n'
                'Camada de drenagem (12%): ${_volumeDrenagem.toStringAsFixed(1)} L',
                style: const TextStyle(fontSize: 12, height: 1.4),
              ),
              const SizedBox(height: 10),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: _ink,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => setState(() {
                  _litrosAdubacao = _volumeSubstrato.clamp(1, 50);
                  _aba = 1;
                }),
                child: const Text('Calcular adubação para este vaso'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAbaAdubacao() {
    final v = _litrosAdubacao;
    final opcoes = [
      (
        'Húmus de minhoca',
        (v * 0.25 * 700).round(),
        'A cada 30–45 dias · 25% da mistura do substrato',
      ),
      (
        'Esterco bovino curtido',
        (v * 80).round(),
        'A cada 40–45 dias · Bem curtido e misturado à terra',
      ),
      (
        'Torta de mamona + farinha de osso',
        (v * 15).round(),
        'A cada 45–60 dias · Mantenha fora do alcance de pets',
      ),
      (
        'Cinzas de madeira + casca de ovo',
        (v * 10).round(),
        'A cada 30–45 dias · Fonte natural de cálcio e potássio',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          children: [3.0, 5.0, 10.0, 15.0, 20.0]
              .map(
                (litro) => ChoiceChip(
                  label: Text('${litro.round()} L'),
                  selected: (_litrosAdubacao - litro).abs() < 0.5,
                  selectedColor: const Color(0xFFEAF3E5),
                  onSelected: (_) => setState(() => _litrosAdubacao = litro),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 8),
        _sliderMedida(
          'Volume de substrato',
          _litrosAdubacao,
          1,
          50,
          (novo) => setState(() => _litrosAdubacao = novo),
          unidade: 'L',
        ),
        const SizedBox(height: 10),
        ...opcoes.map((item) {
          final colheres = math.max(1, (item.$2 / 15).round());
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF3E5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.eco_outlined, color: _sage, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.$1,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${item.$2} g (~$colheres colheres de sopa)',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          color: Color(0xFF56834B),
                        ),
                      ),
                      Text(
                        item.$3,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF718078),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _sliderMedida(
    String titulo,
    double valor,
    double min,
    double max,
    ValueChanged<double> onChanged, {
    String unidade = 'cm',
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              titulo,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
          Text(
            '${valor.toStringAsFixed(unidade == 'L' ? 1 : 0)} $unidade',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: _sage,
            ),
          ),
        ],
      ),
      Slider(
        value: valor.clamp(min, max),
        min: min,
        max: max,
        activeColor: _sage,
        onChanged: onChanged,
      ),
    ],
  );
}

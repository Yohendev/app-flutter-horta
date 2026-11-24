import 'dart:async';

import 'modelos_horta.dart';

class ResultadoIAPlanta {
  const ResultadoIAPlanta({
    required this.especieIdentificada,
    required this.especieConfiavel,
    required this.achadosSugeridos,
  });

  final String? especieIdentificada;
  final bool especieConfiavel;
  final List<AchadoSugeridoIA> achadosSugeridos;
}

class AchadoSugeridoIA {
  const AchadoSugeridoIA({
    required this.deficiencia,
    required this.confianca,
    required this.severidade,
    required this.recomendacao,
    this.evidencia,
  });

  final Deficiencia deficiencia;
  final double confianca;
  final Severidade severidade;
  final String recomendacao;
  final String? evidencia;
}

abstract class ServicoAnaliseFolhaIA {
  Future<ResultadoIAPlanta> analisar({
    required Planta planta,
    required ImagemEscaneada imagem,
  });
}

class ServicoAnaliseFolhaIASimulado implements ServicoAnaliseFolhaIA {
  ServicoAnaliseFolhaIASimulado({
    required this.deficienciaPadrao,
    this.simularFalha = false,
    this.simularInconclusivo = false,
    this.simularSaudavel = false,
  });

  final Deficiencia deficienciaPadrao;
  final bool simularFalha;
  final bool simularInconclusivo;
  final bool simularSaudavel;

  @override
  Future<ResultadoIAPlanta> analisar({
    required Planta planta,
    required ImagemEscaneada imagem,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 850));

    if (simularFalha) {
      throw TimeoutException('Serviço de IA indisponível no momento.');
    }

    if (simularInconclusivo) {
      return const ResultadoIAPlanta(
        especieIdentificada: null,
        especieConfiavel: false,
        achadosSugeridos: [],
      );
    }

    if (simularSaudavel) {
      return ResultadoIAPlanta(
        especieIdentificada: planta.especie.nomePopular,
        especieConfiavel: true,
        achadosSugeridos: const [],
      );
    }

    return ResultadoIAPlanta(
      especieIdentificada: planta.especie.nomePopular,
      especieConfiavel: true,
      achadosSugeridos: [
        AchadoSugeridoIA(
          deficiencia: deficienciaPadrao,
          confianca: 0.86,
          severidade: Severidade.moderada,
          evidencia: 'Folhas mais claras que o padrão da espécie.',
          recomendacao:
              'Complemente a nutrição com adubo orgânico rico em nitrogênio '
              'e observe a evolução nas próximas regas.',
        ),
      ],
    );
  }
}

class ControladorDiagnosticoUC07 {
  ControladorDiagnosticoUC07({required this.servicoIA});

  static const String avisoAgronomico =
      'Orientação de cuidado: este diagnóstico é um apoio inicial e não '
      'substitui orientação agronômica profissional em caso de risco ou perda de cultivo.';

  final ServicoAnaliseFolhaIA servicoIA;

  bool validarQualidadeImagem({
    required bool boaIluminacao,
    required bool focoNitido,
  }) => boaIluminacao && focoNitido;

  /// Executa passos 4 a 10 usando os métodos reais de [Planta] e [Diagnostico].
  Future<Diagnostico> executar({
    required Planta planta,
    required String uriImagem,
    required DateTime capturadaEm,
    required bool temConexao,
  }) async {
    final agora = DateTime.now();
    final diagnostico = planta.iniciarDiagnostico(
      realizadoEm: agora,
      uri: uriImagem,
      capturadaEm: capturadaEm,
    );

    if (!temConexao) {
      diagnostico.finalizar(
        StatusDiagnostico.falhou,
        'Sem conexão com a internet para análise real.',
      );
      return diagnostico;
    }

    try {
      final resposta = await servicoIA.analisar(
        planta: planta,
        imagem: diagnostico.imagem,
      );

      // A4: espécie não identificada / inconclusivo
      if (!resposta.especieConfiavel || resposta.especieIdentificada == null) {
        diagnostico.finalizar(
          StatusDiagnostico.inconclusivo,
          'Não foi possível identificar a espécie com segurança. '
          'Selecione manualmente ou recapture a foto.',
        );
        return diagnostico;
      }

      // Passo 7: registra cada achado antes de finalizar
      for (final item in resposta.achadosSugeridos) {
        diagnostico.adicionarAchado(
          confianca: item.confianca,
          severidade: item.severidade,
          recomendacao: item.recomendacao,
          deficiencia: item.deficiencia,
        );
      }

      // A5: nenhuma deficiência detectada
      if (diagnostico.achados.isEmpty) {
        diagnostico.finalizar(
          StatusDiagnostico.concluido,
          'Espécie ${resposta.especieIdentificada} confirmada. '
          'Nenhuma deficiência detectada.',
        );
        return diagnostico;
      }

      // Fluxo principal de sucesso com deficiência(s)
      final achadoPrincipal = diagnostico.achados.first;
      diagnostico.finalizar(
        StatusDiagnostico.concluido,
        '${achadoPrincipal.deficiencia.nome} '
        '(${resposta.especieIdentificada}).',
      );
      return diagnostico;
    } on TimeoutException catch (e) {
      diagnostico.finalizar(
        StatusDiagnostico.falhou,
        e.message ?? 'Serviço de IA indisponível.',
      );
      return diagnostico;
    } catch (_) {
      diagnostico.finalizar(
        StatusDiagnostico.falhou,
        'Falha ao concluir a análise da imagem.',
      );
      return diagnostico;
    }
  }
}

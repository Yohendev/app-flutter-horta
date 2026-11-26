import '../services/resultado_analise.dart';

enum AcaoDiagnostico {
  abrirPopupDoenca,
  pedirNovaFoto,
  avisoNaoReconhecida,
}

class DecisaoDiagnostico {
  final AcaoDiagnostico acao;
  final String? doencaCorrespondente;
  final String mensagem;
  final int tentativasAtuais;

  DecisaoDiagnostico({
    required this.acao,
    this.doencaCorrespondente,
    required this.mensagem,
    required this.tentativasAtuais,
  });
}

class DiagnosticoController {
  static const int maxTentativas = 3;
  int _tentativas = 0;

  int get tentativas => _tentativas;

  void resetarTentativas() {
    _tentativas = 0;
  }

  String _normalizar(String texto) {
    return texto.trim().toLowerCase();
  }

  String? _encontrarDoencaNaLista(String? nomeRetornado, List<String> artigos) {
    if (nomeRetornado == null || nomeRetornado.isEmpty) return null;

    final alvo = _normalizar(nomeRetornado);

    // 1. Correspondência exata (ignorando caixa e espaços nas pontas)
    for (final item in artigos) {
      if (_normalizar(item) == alvo) {
        return item;
      }
    }

    // 2. Fallback caso a IA retorne o nome com pequeno complemento
    for (final item in artigos) {
      final itemNorm = _normalizar(item);
      if (alvo.contains(itemNorm) || itemNorm.contains(alvo)) {
        return item;
      }
    }

    return null;
  }

  DecisaoDiagnostico avaliarResultado(
    ResultadoAnalise resultado,
    List<String> doencasListadasNosArtigos,
  ) {
    // Caso 1: Doença identificada e presente nos artigos
    if (resultado.status == 'doente') {
      final match = _encontrarDoencaNaLista(
        resultado.doenca,
        doencasListadasNosArtigos,
      );

      if (match != null) {
        resetarTentativas();
        return DecisaoDiagnostico(
          acao: AcaoDiagnostico.abrirPopupDoenca,
          doencaCorrespondente: match,
          mensagem: 'Doença identificada: $match',
          tentativasAtuais: 0,
        );
      }
    }

    // A partir daqui, não houve correspondência válida na lista de artigos
    _tentativas += 1;

    // Se atingiu 3 tentativas em qualquer falha, exibe o aviso final
    if (_tentativas >= maxTentativas) {
      final totalFalhas = _tentativas;
      resetarTentativas(); // Prepara para um próximo ciclo futuro
      return DecisaoDiagnostico(
        acao: AcaoDiagnostico.avisoNaoReconhecida,
        mensagem:
            'Após $totalFalhas tentativas, a doença não foi reconhecida ou não está listada nos artigos do app.',
        tentativasAtuais: totalFalhas,
      );
    }

    // Se ainda restam tentativas e o problema foi foto ruim / não é planta / saudável
    if (resultado.status == 'nao_e_planta' || resultado.status == 'saudavel') {
      return DecisaoDiagnostico(
        acao: AcaoDiagnostico.pedirNovaFoto,
        mensagem:
            'Não foi possível identificar uma doença em uma planta (tentativa $_tentativas de $maxTentativas). Tire a foto novamente com boa iluminação e foco na folha.',
        tentativasAtuais: _tentativas,
      );
    }

    // Caso status seja 'desconhecida' (doença não listada) antes da 3ª tentativa
    return DecisaoDiagnostico(
      acao: AcaoDiagnostico.pedirNovaFoto,
      mensagem:
          'Doença ainda não identificada na lista do app (tentativa $_tentativas de $maxTentativas). Tente tirar outra foto mais próxima da área afetada.',
      tentativasAtuais: _tentativas,
    );
  }
}


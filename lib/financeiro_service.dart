import 'movimentacao.dart';
import 'movimentacao.dart';
import 'valores.dart';

class ResumoFinanceiro {
  final int totalReceitasCentavos;
  final int totalDespesasCentavos;
  final Map<String, int> gastosPorCategoria;

  ResumoFinanceiro._({
    required this.totalReceitasCentavos,
    required this.totalDespesasCentavos,
    required Map<String, int> gastosPorCategoria,
  }) : gastosPorCategoria = Map.unmodifiable(gastosPorCategoria);

  int get saldoCentavos => totalReceitasCentavos - totalDespesasCentavos;
}

class FinanceiroService {
  final List<Movimentacao> _movimentacoes = [];
  int _proximoId = 1;

  Movimentacao cadastrar({
    required String descricao,
    required int valorCentavos,
    required TipoMovimentacao tipo,
    required String categoria,
  }) {
    final movimentacao = Movimentacao(
      id: _proximoId,
      descricao: descricao,
      valorCentavos: valorCentavos,
      tipo: tipo,
      categoria: categoria,
    );
    // Evita ultrapassar a capacidade do inteiro de 64 bits no Dart nativo.
    final totalAtual = _movimentacoes
        .where((item) => item.tipo == tipo)
        .fold(0, (total, item) => total + item.valorCentavos);
    if (totalAtual > 0x7FFFFFFFFFFFFFFF - valorCentavos) {
      throw ArgumentError(
        'O total desse tipo ultrapassaria o limite numérico.',
      );
    }
    _movimentacoes.add(movimentacao);
    _proximoId++;
    return movimentacao;
  }

  List<Movimentacao> listar() => List.unmodifiable(_movimentacoes);

  List<Movimentacao> filtrarPorTipo(TipoMovimentacao tipo) =>
      List.unmodifiable(_movimentacoes.where((item) => item.tipo == tipo));

  List<Movimentacao> filtrarPorCategoria(String categoria) {
    final filtro = categoria.trim().toLowerCase();
    if (filtro.isEmpty) {
      throw ArgumentError('Informe uma categoria para filtrar.');
    }
    return List.unmodifiable(
      _movimentacoes.where((item) => item.categoria.toLowerCase() == filtro),
    );
  }

  void remover(int id) {
    final indice = _movimentacoes.indexWhere((item) => item.id == id);
    if (indice == -1) {
      throw ArgumentError('Não existe movimentação com o identificador $id.');
    }
    _movimentacoes.removeAt(indice);
  }

  ResumoFinanceiro calcularResumo() {
    var receitas = 0;
    var despesas = 0;
    final gastos = <String, int>{};
    for (final item in _movimentacoes) {
      if (item.tipo == TipoMovimentacao.receita) {
        receitas += item.valorCentavos;
      } else {
        despesas += item.valorCentavos;
        final categoria = item.categoria.toLowerCase();
        gastos[categoria] = (gastos[categoria] ?? 0) + item.valorCentavos;
      }
    }
    return ResumoFinanceiro._(
      totalReceitasCentavos: receitas,
      totalDespesasCentavos: despesas,
      gastosPorCategoria: gastos,
    );
  }
}

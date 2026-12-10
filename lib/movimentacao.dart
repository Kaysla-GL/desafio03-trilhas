enum TipoMovimentacao { receita, despesa }

class Movimentacao {
  final int id;
  final String descricao;
  final int valorCentavos;
  final TipoMovimentacao tipo;
  final String categoria;

  Movimentacao({
    required this.id,
    required String descricao,
    required this.valorCentavos,
    required this.tipo,
    required String categoria,
  }) : descricao = descricao.trim(),
       categoria = categoria.trim() {
    if (id <= 0) {
      throw ArgumentError('O identificador deve ser positivo.');
    }
    if (this.descricao.isEmpty || this.categoria.isEmpty) {
      throw ArgumentError('Descrição e categoria não podem ficar vazias.');
    }
    if (valorCentavos <= 0) {
      throw ArgumentError('O valor deve ser positivo.');
    }
  }
}

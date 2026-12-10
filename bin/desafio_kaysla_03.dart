import 'package:desafio_kaysla_03/desafio_kaysla_03.dart';

// Demonstração da base. O menu interativo fica com o segundo integrante.
void main() {
  print('=== Bolso em Dia ===');
  print('Boas-vindas! Organize hoje para realizar amanhã.');
  print('Demonstração com dados fictícios (ainda sem menu interativo).\n');

  final financeiro = FinanceiroService();
  financeiro.cadastrar(
    descricao: 'Bolsa de estudos fictícia',
    valorCentavos: converterParaCentavos('1500,00'),
    tipo: TipoMovimentacao.receita,
    categoria: 'Estudos',
  );
  financeiro.cadastrar(
    descricao: 'Compra fictícia no mercado',
    valorCentavos: converterParaCentavos('125,50'),
    tipo: TipoMovimentacao.despesa,
    categoria: 'Alimentação',
  );

  for (final item in financeiro.listar()) {
    print(
      '#${item.id} | ${item.descricao} | ${formatarReais(item.valorCentavos)}'
      ' | ${item.tipo.name} | ${item.categoria}',
    );
  }
  final resumo = financeiro.calcularResumo();
  print('\nReceitas: ${formatarReais(resumo.totalReceitasCentavos)}');
  print('Despesas: ${formatarReais(resumo.totalDespesasCentavos)}');
  print('Saldo: ${formatarReais(resumo.saldoCentavos)}');
  print('Gastos por categoria:');
  resumo.gastosPorCategoria.forEach((categoria, centavos) {
    print('  $categoria: ${formatarReais(centavos)}');
  });
}

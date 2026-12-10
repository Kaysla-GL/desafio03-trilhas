import 'package:desafio_kaysla_03/desafio_kaysla_03.dart';
import 'package:test/test.dart';

void main() {
  group('Valores monetários', () {
    test('converte reais para centavos com ponto ou vírgula', () {
      expect(converterParaCentavos('1500'), 150000);
      expect(converterParaCentavos(' 25,90 '), 2590);
      expect(converterParaCentavos('25.9'), 2590);
      expect(converterParaCentavos('0,01'), 1);
    });

    for (final entrada in [
      '',
      'abc',
      'NaN',
      'Infinity',
      '-Infinity',
      '0',
      '-1',
      '1,234',
      '1.000,00',
      '1e309',
      '999999999999999999999999',
    ]) {
      test('rejeita entrada inválida: "$entrada"', () {
        expect(() => converterParaCentavos(entrada), throwsFormatException);
      });
    }

    test('exibe reais com duas casas decimais e saldo negativo', () {
      expect(formatarReais(2590), r'R$ 25,90');
      expect(formatarReais(0), r'R$ 0,00');
      expect(formatarReais(-5), r'R$ -0,05');
    });
  });

  group('Movimentacao', () {
    Movimentacao criar({
      int id = 1,
      String descricao = ' Compra fictícia ',
      int valor = 1000,
      String categoria = ' Alimentação ',
    }) => Movimentacao(
      id: id,
      descricao: descricao,
      valorCentavos: valor,
      tipo: TipoMovimentacao.despesa,
      categoria: categoria,
    );

    test('armazena os dados e remove espaços externos', () {
      final item = criar();
      expect(item.id, 1);
      expect(item.descricao, 'Compra fictícia');
      expect(item.valorCentavos, 1000);
      expect(item.tipo, TipoMovimentacao.despesa);
      expect(item.categoria, 'Alimentação');
    });

    test('impede campos vazios, ID inválido e valor não positivo', () {
      expect(() => criar(descricao: '  '), throwsArgumentError);
      expect(() => criar(categoria: '\t'), throwsArgumentError);
      expect(() => criar(id: 0), throwsArgumentError);
      expect(() => criar(valor: 0), throwsArgumentError);
      expect(() => criar(valor: -1), throwsArgumentError);
    });
  });

  group('FinanceiroService', () {
    late FinanceiroService financeiro;

    Movimentacao cadastrar({
      int valor = 2000,
      TipoMovimentacao tipo = TipoMovimentacao.despesa,
      String categoria = 'Alimentação',
    }) => financeiro.cadastrar(
      descricao: 'Registro fictício',
      valorCentavos: valor,
      tipo: tipo,
      categoria: categoria,
    );

    setUp(() => financeiro = FinanceiroService());

    test('começa sem registros e com resumo zerado', () {
      expect(financeiro.listar(), isEmpty);
      final resumo = financeiro.calcularResumo();
      expect(resumo.totalReceitasCentavos, 0);
      expect(resumo.totalDespesasCentavos, 0);
      expect(resumo.saldoCentavos, 0);
      expect(resumo.gastosPorCategoria, isEmpty);
    });

    test('cadastra e lista sem reutilizar IDs removidos', () {
      final primeira = cadastrar();
      final segunda = cadastrar(tipo: TipoMovimentacao.receita);
      expect(financeiro.listar(), [primeira, segunda]);
      financeiro.remover(segunda.id);
      final terceira = cadastrar();
      expect(terceira.id, greaterThan(segunda.id));
      expect(financeiro.listar(), [primeira, terceira]);
    });

    test('cadastro inválido não altera a lista nem consome ID', () {
      expect(() => cadastrar(valor: -1), throwsArgumentError);
      expect(financeiro.listar(), isEmpty);
      expect(cadastrar().id, 1);
    });

    test('filtra os dois tipos e categoria ignorando maiúsculas', () {
      final despesa = cadastrar();
      final receita = cadastrar(
        tipo: TipoMovimentacao.receita,
        categoria: 'Trabalho',
      );
      expect(financeiro.filtrarPorTipo(TipoMovimentacao.despesa), [despesa]);
      expect(financeiro.filtrarPorTipo(TipoMovimentacao.receita), [receita]);
      expect(financeiro.filtrarPorCategoria(' ALIMENTAÇÃO '), [despesa]);
      expect(financeiro.filtrarPorCategoria('Lazer'), isEmpty);
      expect(() => financeiro.filtrarPorCategoria(' '), throwsArgumentError);
    });

    test('calcula totais, saldo negativo e somente despesas por categoria', () {
      cadastrar(
        valor: 1000,
        tipo: TipoMovimentacao.receita,
        categoria: 'Trabalho',
      );
      cadastrar(valor: 1200);
      cadastrar(valor: 300, categoria: ' alimentação ');
      cadastrar(valor: 500, categoria: 'Transporte');
      final resumo = financeiro.calcularResumo();
      expect(resumo.totalReceitasCentavos, 1000);
      expect(resumo.totalDespesasCentavos, 2000);
      expect(resumo.saldoCentavos, -1000);
      expect(resumo.gastosPorCategoria, {
        'alimentação': 1500,
        'transporte': 500,
      });
    });

    test('remoção atualiza os totais e elimina categorias sem despesas', () {
      final receita = cadastrar(valor: 10000, tipo: TipoMovimentacao.receita);
      final despesa = cadastrar(valor: 2500);
      financeiro.remover(despesa.id);
      expect(financeiro.calcularResumo().saldoCentavos, 10000);
      expect(financeiro.calcularResumo().gastosPorCategoria, isEmpty);
      financeiro.remover(receita.id);
      expect(financeiro.calcularResumo().saldoCentavos, 0);
    });

    test('ID inexistente gera erro e preserva os registros', () {
      final item = cadastrar();
      expect(() => financeiro.remover(999), throwsArgumentError);
      expect(financeiro.listar(), [item]);
    });

    test('retornos são cópias protegidas contra alteração externa', () {
      cadastrar();
      final lista = financeiro.listar();
      final resumo = financeiro.calcularResumo();
      expect(() => lista.clear(), throwsUnsupportedError);
      expect(() => resumo.gastosPorCategoria.clear(), throwsUnsupportedError);
      cadastrar();
      expect(lista, hasLength(1));
      expect(resumo.totalDespesasCentavos, 2000);
      expect(financeiro.listar(), hasLength(2));
    });

    test('impede estouro do limite numérico sem alterar o estado', () {
      final item = cadastrar(valor: 0x7FFFFFFFFFFFFFFF);
      expect(() => cadastrar(valor: 1), throwsArgumentError);
      expect(financeiro.listar(), [item]);
      expect(
        financeiro.calcularResumo().totalDespesasCentavos,
        0x7FFFFFFFFFFFFFFF,
      );
      financeiro.remover(item.id);
      expect(cadastrar().id, 2);
    });

    test('soma centavos sem erro de ponto flutuante', () {
      cadastrar(valor: converterParaCentavos('0,10'));
      cadastrar(valor: converterParaCentavos('0,20'));
      expect(financeiro.calcularResumo().totalDespesasCentavos, 30);
    });
  });
}

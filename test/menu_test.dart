import 'package:desafio_kaysla_03/desafio_kaysla_03.dart';
import 'package:desafio_kaysla_03/menu.dart';
import 'package:test/test.dart';

void main() {
  group('Funções auxiliares do menu', () {
    test('capitalizar coloca a primeira letra em maiúscula', () {
      expect(capitalizar('alimentação'), 'Alimentação');
      expect(capitalizar('receita'), 'Receita');
      expect(capitalizar(''), '');
    });

    test('mensagemDeErro devolve só o texto do erro', () {
      expect(mensagemDeErro(ArgumentError('ID inválido.')), 'ID inválido.');
      expect(
        mensagemDeErro(FormatException('Valor inválido.')),
        'Valor inválido.',
      );
    });

    test('linhaMovimentacao mostra id, descrição, valor, tipo e categoria', () {
      final item = Movimentacao(
        id: 3,
        descricao: 'Mercado',
        valorCentavos: 12550,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Alimentação',
      );
      final linha = linhaMovimentacao(item);
      expect(linha.contains('#3'), true);
      expect(linha.contains('Mercado'), true);
      expect(linha.contains('R\$ 125,50'), true);
      expect(linha.contains('despesa'), true);
      expect(linha.contains('Alimentação'), true);
    });
  });
}
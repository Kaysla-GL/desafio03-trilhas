import 'dart:io';

import 'financeiro_service.dart';
import 'movimentacao.dart';
import 'valores.dart';
import 'financeiro_service.dart';

const nomeApp = 'Bolso em Dia';

/// Lançada quando o terminal não tem mais entrada (stdin devolveu null).
class EntradaEncerrada implements Exception {}

void exibirBoasVindas() {
  print('=====================================');
  print('            $nomeApp');
  print('=====================================');
  print('Boas-vindas! Organize hoje para realizar amanhã.\n');
}

void exibirMenu() {
  print('------------- MENU -------------');
  print('1 - Cadastrar receita');
  print('2 - Cadastrar despesa');
  print('3 - Listar movimentações');
  print('4 - Filtrar por tipo');
  print('5 - Filtrar por categoria');
  print('6 - Remover pelo identificador');
  print('7 - Consultar resumo financeiro');
  print('0 - Sair');
}
/// Lê uma linha do terminal. Se a leitura retornar null, encerra a interação.
String lerTexto(String pergunta) {
  stdout.write(pergunta);
  final linha = stdin.readLineSync();
  if (linha == null) {
    throw EntradaEncerrada();
  }
  return linha;
}

/// Transforma qualquer erro em uma mensagem simples para o usuário.
String mensagemDeErro(Object erro) {
  if (erro is ArgumentError) {
    return erro.message.toString();
  }
  if (erro is FormatException) {
    return erro.message;
  }
  return erro.toString();
}
/// Lê um texto e recusa respostas vazias.
String lerTextoObrigatorio(String pergunta, String campo) {
  final texto = lerTexto(pergunta).trim();
  if (texto.isEmpty) {
    throw ArgumentError('$campo não pode ficar em branco.');
  }
  return texto;
}

String capitalizar(String texto) {
  if (texto.isEmpty) {
    return texto;
  }
  return '${texto[0].toUpperCase()}${texto.substring(1)}';
}

void cadastrarMovimentacao(
  FinanceiroService financeiro,
  TipoMovimentacao tipo,
) {
  final nomeTipo = tipo.name; // 'receita' ou 'despesa'
  print('--- Cadastrar $nomeTipo ---');

  final descricao = lerTextoObrigatorio('Descrição: ', 'A descrição');
  final valorCentavos = converterParaCentavos(lerTexto('Valor (ex.: 25,90): '));
  final categoria = lerTextoObrigatorio('Categoria: ', 'A categoria');

  final item = financeiro.cadastrar(
    descricao: descricao,
    valorCentavos: valorCentavos,
    tipo: tipo,
    categoria: categoria,
  );
  print(
    '\n${capitalizar(nomeTipo)} cadastrada com sucesso! '
    'ID: ${item.id} | ${formatarReais(item.valorCentavos)}\n',
  );
}
String linhaMovimentacao(Movimentacao item) {
  final id = '#${item.id}'.padRight(5);
  final descricao = item.descricao.padRight(24);
  final valor = formatarReais(item.valorCentavos).padLeft(14);
  final tipo = item.tipo.name.padRight(8);
  return '$id $descricao $valor  $tipo ${item.categoria}';
}

void exibirMovimentacoes(List<Movimentacao> itens, String titulo) {
  print('--- $titulo ---');
  if (itens.isEmpty) {
    print('Nenhuma movimentação encontrada.\n');
    return;
  }
  final id = 'ID'.padRight(5);
  final descricao = 'Descrição'.padRight(24);
  final valor = 'Valor'.padLeft(14);
  final tipo = 'Tipo'.padRight(8);
  print('$id $descricao $valor  $tipo Categoria');
  for (final item in itens) {
    print(linhaMovimentacao(item));
  }
  print('Total: ${itens.length} registro(s).\n');
}

void consultarPorTipo(FinanceiroService financeiro) {
  print('--- Filtrar por tipo ---');
  print('1 - Receitas');
  print('2 - Despesas');
  final opcao = lerTexto('Escolha o tipo: ').trim();
  final tipo = switch (opcao) {
    '1' => TipoMovimentacao.receita,
    '2' => TipoMovimentacao.despesa,
    _ => throw ArgumentError('Tipo inválido. Digite 1 ou 2.'),
  };
  print('');
  exibirMovimentacoes(
    financeiro.filtrarPorTipo(tipo),
    'Movimentações do tipo ${tipo.name}',
  );
}

void consultarPorCategoria(FinanceiroService financeiro) {
  print('--- Filtrar por categoria ---');
  final categoria = lerTextoObrigatorio('Categoria: ', 'A categoria');
  print('');
  exibirMovimentacoes(
    financeiro.filtrarPorCategoria(categoria),
    'Categoria: $categoria',
  );
}
void removerMovimentacao(FinanceiroService financeiro) {
  final itens = financeiro.listar();
  if (itens.isEmpty) {
    print('Não há movimentações para remover.\n');
    return;
  }
  exibirMovimentacoes(itens, 'Movimentações cadastradas');

  final id = int.tryParse(lerTexto('ID da movimentação a remover: ').trim());
  if (id == null) {
    throw FormatException('O identificador deve ser um número inteiro.');
  }
  financeiro.remover(id); // lança ArgumentError se o ID não existir
  print('\nMovimentação #$id removida. Os totais foram atualizados.\n');
}
/// Simula o carregamento e mostra o resumo financeiro.
Future<void> exibirResumo(FinanceiroService financeiro) async {
  print('Carregando resumo financeiro...');
  await Future.delayed(const Duration(seconds: 1));

  final resumo = financeiro.calcularResumo();
  print('\n--- Resumo financeiro ---');
  print('Total de receitas: ${formatarReais(resumo.totalReceitasCentavos)}');
  print('Total de despesas: ${formatarReais(resumo.totalDespesasCentavos)}');
  print('Saldo:             ${formatarReais(resumo.saldoCentavos)}');

  print('\nGastos por categoria:');
  if (resumo.gastosPorCategoria.isEmpty) {
    print('  Nenhuma despesa cadastrada.');
  } else {
    resumo.gastosPorCategoria.forEach((categoria, centavos) {
      print('  ${capitalizar(categoria)}: ${formatarReais(centavos)}');
    });
  }
  print('');
}
// Executa o menu principal, interagindo com o usuário até que ele decida sair.
Future<void> executarMenu(FinanceiroService financeiro) async {
  exibirBoasVindas();
  var executando = true;

  while (executando) {
    exibirMenu();
    try {
      final opcao = lerTexto('Escolha uma opção: ').trim();
      print('');
      switch (opcao) {
        case '1':
            cadastrarMovimentacao(financeiro, TipoMovimentacao.receita);
        case '2':
            cadastrarMovimentacao(financeiro, TipoMovimentacao.despesa);
        case '3':
            exibirMovimentacoes(financeiro.listar(), 'Todas as movimentações');
        case '4':
            consultarPorTipo(financeiro);
        case '5':
            consultarPorCategoria(financeiro);
        case '6':
            removerMovimentacao(financeiro);
        case '7':
            await exibirResumo(financeiro);
        case '0':
          print('Obrigado por usar o $nomeApp. Até logo!');
          executando = false;
        default:
          print('Opção inválida. Digite um número de 0 a 7.\n');
      }
    } on EntradaEncerrada {
      print('\nEntrada encerrada. Até logo!');
      executando = false;
    } catch (erro) {
      print('Erro: ${mensagemDeErro(erro)}\n');
    }
  }
}
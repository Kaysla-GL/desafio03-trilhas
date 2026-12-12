import 'dart:io';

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
        case '2':
        case '3':
        case '4':
        case '5':
        case '6':
        case '7':
          print('Esta opção ainda está em construção.\n');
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
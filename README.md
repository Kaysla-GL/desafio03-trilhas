# Bolso em Dia

**Desafio 3 — Meu Gerenciador Financeiro**

- **Integrante 1:** preencher nome completo
- **Integrante 2:** preencher nome completo
- **Trilha:** preencher nome da trilha

Gerenciador financeiro em Dart para registrar receitas e despesas, consultar
movimentações e acompanhar o saldo. Os dados ficam somente na memória durante
a execução. Não utiliza Flutter, banco de dados ou APIs externas.

## Etapa atual

Esta é a primeira parte do trabalho da dupla: classes, regras financeiras e
testes. O `dart run` executa uma demonstração com dados fictícios, **ainda sem
menu interativo**. O segundo integrante implementará o menu e o carregamento
assíncrono antes da entrega.

## Funcionalidades da base

- Cadastro de receitas e despesas com ID único, descrição, valor, tipo e categoria.
- Listagem e filtros por tipo ou categoria.
- Remoção por identificador, sem reutilizar IDs durante a execução.
- Resumo com receitas, despesas, saldo e gastos por categoria.
- Validação de campos vazios, valores inválidos e identificadores inexistentes.
- Apresentação em reais com duas casas decimais e saldo que pode ser negativo.

Categorias são livres. Filtros e agrupamentos ignoram maiúsculas e espaços
externos: `Alimentação` e ` alimentação ` pertencem ao mesmo grupo. Acentos
continuam significativos: `Alimentacao` é uma categoria diferente.

## Execução

Requisito: **Dart SDK 3.10.8 ou superior, na série 3.x**.

Dentro da pasta do projeto:

```sh
dart pub get
dart run
```

A demonstração registra uma receita fictícia de R$ 1500,00 e uma despesa de
R$ 125,50, resultando no saldo **R$ 1374,50**.

## Testes

```sh
dart format --output=none --set-exit-if-changed bin lib test
dart analyze
dart test
```

Os testes verificam cadastro, filtros, remoção, totais, categorias, saldo
negativo, proteção das coleções e rejeição de entradas inválidas.

## Estrutura

Projeto iniciado com `dart create --template=console --force .`, mantendo a
estrutura gerada pelo Dart:

```text
bin/desafio_kaysla_03.dart       Demonstração; será substituída pelo menu
lib/desafio_kaysla_03.dart       Exportações para importar a base
lib/movimentacao.dart           Classe Movimentacao e enum dos tipos
lib/financeiro_service.dart     Regras, List de registros e resumo com Map
lib/valores.dart                Conversão e formatação monetária
test/desafio_kaysla_03_test.dart Testes automatizados
```

## Como o segundo integrante utiliza a base

Importe a biblioteca e mantenha **uma única instância** do serviço fora do laço
do menu:

```dart
import 'package:desafio_kaysla_03/desafio_kaysla_03.dart';

final financeiro = FinanceiroService();
```

| Chamada | Resultado |
| --- | --- |
| `cadastrar(descricao: ..., valorCentavos: ..., tipo: ..., categoria: ...)` | Retorna a movimentação com ID gerado |
| `listar()` | Lista todas as movimentações |
| `filtrarPorTipo(TipoMovimentacao.receita)` | Lista receitas; também aceita `.despesa` |
| `filtrarPorCategoria('Alimentação')` | Lista os registros da categoria |
| `remover(id)` | Remove o registro ou lança `ArgumentError` se não existir |
| `calcularResumo()` | Retorna totais e gastos por categoria |

Cada registro possui `id`, `descricao`, `valorCentavos`, `tipo` e `categoria`.
O resumo possui `totalReceitasCentavos`, `totalDespesasCentavos`, `saldoCentavos`
e `gastosPorCategoria`. Listas e Map retornados são cópias não modificáveis:
use os métodos do serviço para cadastrar e remover.

### Valores e erros

Valores são armazenados em **centavos inteiros** para evitar erros de precisão.
R$ 25,90 corresponde a `2590`. Use `converterParaCentavos(entrada)` antes do
cadastro e `formatarReais(centavos)` para exibir valores.

A conversão aceita `25`, `25,9`, `25,90` ou `25.90`, sem separador de milhares e
com até duas casas decimais. Rejeita zero, negativos, texto, `NaN`, infinitos,
notação científica e números fora da capacidade do inteiro nativo de 64 bits.
Não arredonda frações de centavo silenciosamente.

- Conversão inválida lança `FormatException`.
- Descrição/categoria vazias, valor não positivo e ID inexistente lançam
  `ArgumentError`.
- O menu deve capturar esses erros com `try/catch`, mostrar a mensagem e
  continuar executando.
- Use `int.tryParse` para o ID e valide a opção de tipo antes do cadastro.
- Se `stdin.readLineSync()` retornar `null`, encerre a interação em vez de
  repetir leituras indefinidamente.

### Parte do segundo integrante

Substituir a demonstração em `bin/` pelo ponto de entrada do menu. As funções
auxiliares podem ficar em `lib/menu.dart`. Implementar:

1. Menu em laço com cadastro, listagem, filtros, remoção, resumo e saída.
2. Leitura com `stdin.readLineSync()`, validações e mensagens de erro.
3. Listagem de todos os dados e identificadores; mensagem para listas vazias.
4. Resumo assíncrono com `Future`, `async`, `await` e `Future.delayed`.

A simulação de carregamento fica na apresentação, sem duplicar os cálculos:

```dart
Future<void> exibirResumo(FinanceiroService financeiro) async {
  print('Carregando resumo financeiro...');
  await Future.delayed(const Duration(seconds: 1));
  final resumo = financeiro.calcularResumo();
  print('Receitas: ${formatarReais(resumo.totalReceitasCentavos)}');
  print('Despesas: ${formatarReais(resumo.totalDespesasCentavos)}');
  print('Saldo: ${formatarReais(resumo.saldoCentavos)}');
  resumo.gastosPorCategoria.forEach((categoria, centavos) {
    print('$categoria: ${formatarReais(centavos)}');
  });
}
```

O `main` deverá ser `Future<void> main() async`, e a opção do menu deverá chamar
`await exibirResumo(financeiro)`, para não mostrar o próximo menu antes do resumo.

## Checklist da entrega conjunta

- [ ] Integrar o menu e o carregamento assíncrono.
- [ ] Testar listas e resumo vazios.
- [ ] Cadastrar receita R$ 1500,00 e despesas R$ 125,50 e R$ 24,50 em Alimentação:
      receitas R$ 1500,00, despesas R$ 150,00, saldo R$ 1350,00 e alimentação
      R$ 150,00.
- [ ] Conferir os filtros por tipo e categoria.
- [ ] Remover a despesa de R$ 24,50: saldo R$ 1374,50.
- [ ] Remover a receita: saldo R$ -125,50.
- [ ] Conferir mensagem de carregamento antes do resultado.
- [ ] Tentar opções inválidas, ID inexistente, campos vazios e valores inválidos,
      sem interromper a execução.
- [ ] Sair e executar novamente: a memória deve começar vazia.
- [ ] Executar `dart analyze` e `dart test` depois da integração.
- [ ] Preencher nomes e trilha e atualizar este README para a versão integrada.
- [ ] Gravar e enviar o vídeo obrigatório demonstrando o programa completo.
- [ ] Configurar o repositório remoto e enviar o projeto quando combinado.

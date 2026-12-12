# Bolso em Dia

**Desafio 3 — Meu Gerenciador Financeiro**

- **Integrante 1:** Kaysla Gabriele da Silva Loiola
- **Integrante 2:** Sergio Henrique Lopes Avis Junior
- **Trilha:** Desenvolvimento Mobile

Gerenciador financeiro em Dart para registrar receitas e despesas, consultar
movimentações e acompanhar o saldo. Os dados ficam somente na memória durante
a execução. Não utiliza Flutter, banco de dados ou APIs externas.

## Status

Projeto **completo**: classes, regras financeiras, testes e o **menu
interativo** com resumo assíncrono estão prontos. O `dart run` abre o menu e
ele só fecha quando a pessoa escolhe **0 - Sair** (ou quando o terminal não tem
mais entrada).

## Menu

```text
1 - Cadastrar receita
2 - Cadastrar despesa
3 - Listar movimentações
4 - Filtrar por tipo
5 - Filtrar por categoria
6 - Remover pelo identificador
7 - Consultar resumo financeiro
0 - Sair
```

Entradas inválidas (opção inexistente, descrição ou categoria em branco, valor
inválido, ID não numérico ou inexistente) mostram uma mensagem de erro e voltam
ao menu, sem encerrar o programa.

## Funcionalidades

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

Exemplo para testar (dados fictícios): cadastre uma receita de R$ 1500,00 e
duas despesas de R$ 125,50 e R$ 24,50 em Alimentação. O resumo deve mostrar
receitas R$ 1500,00, despesas R$ 150,00 e saldo **R$ 1350,00**.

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
bin/desafio_kaysla_03.dart       Ponto de entrada: cria o serviço e inicia o menu
lib/menu.dart                   Menu, leitura do terminal e resumo assíncrono
lib/desafio_kaysla_03.dart       Exportações para importar a base
lib/movimentacao.dart           Classe Movimentacao e enum dos tipos
lib/financeiro_service.dart     Regras, List de registros e resumo com Map
lib/valores.dart                Conversão e formatação monetária
test/desafio_kaysla_03_test.dart Testes das regras financeiras
test/menu_test.dart             Testes das funções auxiliares do menu
```

## Como o menu utiliza a base

O menu importa a biblioteca e mantém **uma única instância** do serviço fora do laço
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

### Resumo assíncrono

A simulação de carregamento fica em `exibirResumo`, em `lib/menu.dart`, sem
duplicar os cálculos. Ela mostra "Carregando resumo financeiro...", aguarda
`Future.delayed` de 1 segundo e depois exibe os valores. O `main` é
`Future<void> main() async` e a opção 7 usa `await`, então o menu só reaparece
depois do resumo.

## Checklist da entrega conjunta

- [x] Integrar o menu e o carregamento assíncrono.
- [x] Testar listas e resumo vazios.
- [x] Cadastrar receita R$ 1500,00 e despesas R$ 125,50 e R$ 24,50 em Alimentação:
      receitas R$ 1500,00, despesas R$ 150,00, saldo R$ 1350,00 e alimentação
      R$ 150,00.
- [x] Conferir os filtros por tipo e categoria.
- [x] Remover a despesa de R$ 24,50: saldo R$ 1374,50.
- [x] Remover a receita: saldo R$ -125,50.
- [x] Conferir mensagem de carregamento antes do resultado.
- [x] Tentar opções inválidas, ID inexistente, campos vazios e valores inválidos,
      sem interromper a execução.
- [x] Sair e executar novamente: a memória deve começar vazia.
- [x] Executar `dart analyze` e `dart test` depois da integração.
- [x] Preencher o nome do segundo integrante e atualizar este README para a versão integrada.
- [ ] Gravar e enviar o vídeo obrigatório demonstrando o programa completo.
- [ ] Configurar o repositório remoto e enviar o projeto quando combinado.

## Uso de IA

Usamos IA  como apoio. SOBRE O QUE VOCÊS FIZERAM: **Organizoua ideia e separação de partes para um tranalho justo entre membros  da equipe, melhoria na parte organizacional do codigo de forma mais limpa e descritiva e ajuda na parte de descrição dos commits paras facil entendimento de ambas as partes.**

- **Como ajudou:** sugeriu a organização do menu em `lib/menu.dart` e exemplos
  de leitura, validação e `try/catch`.
- **O que adaptamos:** nomes, textos do menu, formato da listagem e do resumo.
- **Como verificamos:** `dart analyze`, `dart test` e `dart run` passando por
  todas as opções, com entradas válidas e inválidas.
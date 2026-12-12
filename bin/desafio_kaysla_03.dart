import 'package:desafio_kaysla_03/desafio_kaysla_03.dart';
import 'package:desafio_kaysla_03/menu.dart';

Future<void> main() async {
  // Uma única instância fora do laço, para manter os registros em memória.
  final financeiro = FinanceiroService();
  await executarMenu(financeiro);
}
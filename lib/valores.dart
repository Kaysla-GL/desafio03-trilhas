/// Converte reais sem separador de milhares e com até duas casas decimais.
int converterParaCentavos(String entrada) {
  final texto = entrada.trim();
  if (!RegExp(r'^\d+([.,]\d{1,2})?$').hasMatch(texto)) {
    throw FormatException('Digite um valor positivo, como 25,90 ou 25.90.');
  }
  final partes = texto.replaceAll(',', '.').split('.');
  final decimais = partes.length == 2 ? partes[1].padRight(2, '0') : '00';
  final centavos = int.tryParse('${partes[0]}$decimais');
  if (centavos == null || centavos <= 0) {
    throw FormatException('Valor fora do limite ou menor que um centavo.');
  }
  return centavos;
}

String formatarReais(int centavos) {
  final sinal = centavos < 0 ? '-' : '';
  final absoluto = centavos.abs();
  final reais = absoluto ~/ 100;
  final decimais = (absoluto % 100).toString().padLeft(2, '0');
  return 'R\$ $sinal$reais,$decimais';
}

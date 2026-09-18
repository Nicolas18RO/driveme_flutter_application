import 'package:intl/intl.dart';

/// Utilidad centralizada para formateo de moneda en Pesos Colombianos (COP).
///
/// Implementa NumberFormat con configuración regional 'es_CO', sin decimales
/// y separador de miles por punto (ej: $ 8.500 COP).
class FormatoMoneda {
  static final NumberFormat _copFormatter = NumberFormat.currency(
    locale: 'es_CO',
    symbol: r'$',
    decimalDigits: 0,
  );

  /// Convierte un valor numérico a formato COP estándar: "$ 8.500"
  static String aCop(num? valor) {
    if (valor == null) return r'$ 0';
    return _copFormatter.format(valor).trim();
  }

  /// Convierte un valor numérico a formato COP con sigla: "$ 8.500 COP"
  static String aCopConSufijo(num? valor) {
    if (valor == null) return r'$ 0 COP';
    return '${_copFormatter.format(valor).trim()} COP';
  }
}

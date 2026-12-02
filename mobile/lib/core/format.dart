/// Formatos en español: fechas cortas, kilos y moneda con coma decimal.
const _meses = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];

String _dos(int n) => n.toString().padLeft(2, '0');

/// "12 dic 2026"
String fechaCorta(DateTime d) => '${_dos(d.day)} ${_meses[d.month - 1]} ${d.year}';

/// "10:15"
String hora(DateTime d) => '${_dos(d.hour)}:${_dos(d.minute)}';

/// "10 dic 2026, 08:15"
String fechaHora(DateTime d) => '${fechaCorta(d)}, ${hora(d)}';

/// "420 kg" o "412,5 kg"
String kilos(double v) {
  final texto = v % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(1).replaceAll('.', ',');
  return '$texto kg';
}

/// "$1.420,50"
String moneda(double v) {
  final negativo = v < 0;
  final centavos = (v.abs() * 100).round();
  final entero = (centavos ~/ 100).toString().replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+$)'),
        (m) => '${m[1]}.',
      );
  return '${negativo ? '-' : ''}\$$entero,${_dos(centavos % 100)}';
}

/// "$0,85 / kg"
String precioKg(double v) => '${moneda(v)} / kg';

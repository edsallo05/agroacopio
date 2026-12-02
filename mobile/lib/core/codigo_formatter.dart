import 'package:flutter/services.dart';

/// Convierte lo que se escribe a mayúsculas, conservando la posición del cursor.
class MayusculasFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue viejo, TextEditingValue nuevo) =>
      nuevo.copyWith(text: nuevo.text.toUpperCase());
}

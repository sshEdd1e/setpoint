import 'package:flutter/material.dart';

/// Cor principal do SetPoint (verde de quadra de tênis).
const Color kSetPointGreen = Color(0xFF2E7D32);

ThemeData buildSetPointTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: kSetPointGreen),
  );
}

/// Decoração padrão dos campos de formulário.
InputDecoration fieldDecoration(String label, {String? hint, IconData? icon}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: icon == null ? null : Icon(icon),
    border: const OutlineInputBorder(),
  );
}

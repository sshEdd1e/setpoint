import 'formatters.dart';

/// Validações dos formulários. Retornam `null` quando o valor é válido ou a
/// mensagem de erro que deve ser exibida ao usuário.

String? validateFullName(String? value) {
  final name = normalizeName(value ?? '');
  if (name.isEmpty) return 'Informe seu nome completo';
  if (name.length > 80) return 'Nome muito longo (máximo de 80 caracteres)';
  final parts = name.split(' ');
  if (parts.length < 2 || parts.any((p) => p.length < 2)) {
    return 'Informe nome e sobrenome';
  }
  if (RegExp(r'[0-9]').hasMatch(name)) return 'O nome não pode conter números';
  return null;
}

String? validatePhone(String? value) {
  final digits = onlyDigits(value ?? '');
  if (digits.isEmpty) return 'Informe um telefone para contato';
  if (digits.length != 10 && digits.length != 11) {
    return 'Informe DDD + número (10 ou 11 dígitos)';
  }
  return null;
}

String? validateEmail(String? value) {
  final email = (value ?? '').trim();
  if (email.isEmpty) return 'Informe o e-mail';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
    return 'E-mail inválido';
  }
  return null;
}

String? validateRequired(String? value) {
  if ((value ?? '').trim().isEmpty) return 'Campo obrigatório';
  return null;
}

String? validatePrice(String? value) {
  final text = (value ?? '').trim().replaceAll(',', '.');
  if (text.isEmpty) return 'Campo obrigatório';
  final price = double.tryParse(text);
  if (price == null || price < 0) return 'Valor inválido';
  return null;
}

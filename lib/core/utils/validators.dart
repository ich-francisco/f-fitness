import 'package:f_fitness/core/constants/app_strings.dart';

/// Validadores reutilizáveis para formulários.
abstract final class Validators {
  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );
  static final RegExp _hasLetterRegex = RegExp(r'[A-Za-z]');
  static final RegExp _hasDigitRegex = RegExp(r'\d');

  static const int maxEmailLength = 254;
  static const int maxNameLength = 120;
  static const int maxPasswordLength = 128;

  static String? required(String? value, {String message = AppStrings.requiredField}) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return AppStrings.requiredField;
    if (text.length > maxEmailLength || !_emailRegex.hasMatch(text)) {
      return AppStrings.invalidEmail;
    }
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return AppStrings.requiredField;
    if (text.length < 6) return AppStrings.shortPassword;
    if (text.length > maxPasswordLength) return AppStrings.longPassword;
    return null;
  }

  static String? strongPassword(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return AppStrings.requiredField;
    if (text.length > maxPasswordLength) return AppStrings.longPassword;
    if (text.length < 8 ||
        !_hasLetterRegex.hasMatch(text) ||
        !_hasDigitRegex.hasMatch(text)) {
      return AppStrings.weakNewPassword;
    }
    return null;
  }

  static String? fullName(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return AppStrings.requiredField;
    if (text.length < 2) return AppStrings.shortName;
    if (text.length > maxNameLength) return AppStrings.longName;
    return null;
  }
}

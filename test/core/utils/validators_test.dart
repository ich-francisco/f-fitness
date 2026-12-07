import 'package:f_fitness/core/constants/app_strings.dart';
import 'package:f_fitness/core/utils/date_utils.dart';
import 'package:f_fitness/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators', () {
    test('email valida formato corretamente', () {
      expect(Validators.email(''), AppStrings.requiredField);
      expect(Validators.email('invalido'), AppStrings.invalidEmail);
      expect(Validators.email('usuario@email.com'), isNull);
    });

    test('password exige mínimo de 6 caracteres', () {
      expect(Validators.password(''), AppStrings.requiredField);
      expect(Validators.password('12345'), AppStrings.shortPassword);
      expect(Validators.password('123456'), isNull);
    });

    test('fullName exige ao menos 2 caracteres', () {
      expect(Validators.fullName('   '), AppStrings.requiredField);
      expect(Validators.fullName('A'), AppStrings.shortName);
      expect(Validators.fullName('João Silva'), isNull);
    });

    test('aplica limites máximos alinhados às regras do Firestore', () {
      final longEmail = '${'a' * 246}@email.com'; // 256 chars (> 254)
      expect(Validators.email(longEmail), AppStrings.invalidEmail);
      expect(Validators.fullName('A' * 121), AppStrings.longName);
      expect(Validators.password('1' * 129), AppStrings.longPassword);
    });

    test('strongPassword exige 8+ caracteres com letras e números', () {
      expect(Validators.strongPassword(''), AppStrings.requiredField);
      expect(Validators.strongPassword('12345678'), AppStrings.weakNewPassword);
      expect(Validators.strongPassword('abcdefgh'), AppStrings.weakNewPassword);
      expect(Validators.strongPassword('Abc1234'), AppStrings.weakNewPassword);
      expect(Validators.strongPassword('Abc12345'), isNull);
      expect(Validators.strongPassword('A1${'x' * 127}'), AppStrings.longPassword);
    });
  });

  group('AppDateUtils', () {
    test('normalizeSearch remove acentos e converte para minúsculas', () {
      expect(
        AppDateUtils.normalizeSearch('  Elevação Lateral  '),
        'elevacao lateral',
      );
      expect(AppDateUtils.normalizeSearch('Bíceps'), 'biceps');
    });

    test('startOfWeek retorna sempre a segunda-feira', () {
      // Quarta-feira, 18/11/2026
      final wednesday = DateTime(2026, 11, 18, 15, 30);
      final monday = AppDateUtils.startOfWeek(wednesday);
      expect(monday, DateTime(2026, 11, 16));
      expect(monday.weekday, DateTime.monday);
    });
  });
}

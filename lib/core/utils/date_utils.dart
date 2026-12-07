/// Utilitários puros de data e calendário para o dashboard e overview.
abstract final class AppDateUtils {
  /// Remove hora/minuto/segundo mantendo apenas a data local.
  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Segunda-feira da semana de [reference].
  static DateTime startOfWeek(DateTime reference) {
    final clean = dateOnly(reference);
    final diff = clean.weekday - DateTime.monday;
    return clean.subtract(Duration(days: diff));
  }

  /// Lista dos 7 dias da semana (segunda a domingo) de [reference].
  static List<DateTime> weekDays(DateTime reference) {
    final start = startOfWeek(reference);
    return List<DateTime>.generate(7, (i) => start.add(Duration(days: i)));
  }

  /// Quantidade de dias em um mês específico.
  static int daysInMonth(int year, int month) =>
      DateTime(year, month + 1, 0).day;

  /// Rótulo relativo em português ("Hoje", "Ontem", "Há X dias").
  static String relativeDayLabel(DateTime date, {DateTime? now}) {
    final today = dateOnly(now ?? DateTime.now());
    final target = dateOnly(date);
    final diff = today.difference(target).inDays;
    if (diff == 0) return 'Hoje';
    if (diff == 1) return 'Ontem';
    if (diff > 1 && diff < 7) return 'Há $diff dias';
    final d = target.day.toString().padLeft(2, '0');
    final m = target.month.toString().padLeft(2, '0');
    return '$d/$m/${target.year}';
  }

  /// Remove acentos e converte para minúsculas para busca de exercícios.
  static String normalizeSearch(String input) {
    const withDiacritics = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
    const withoutDiacritics = 'aaaaaeeeeiiiiooooouuuucn';
    var result = input.toLowerCase().trim();
    for (var i = 0; i < withDiacritics.length; i++) {
      result = result.replaceAll(withDiacritics[i], withoutDiacritics[i]);
    }
    return result;
  }
}

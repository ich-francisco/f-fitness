import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';

/// Saudação principal ("Olá, Nome!") e data atual por extenso.
class GreetingHeader extends StatelessWidget {
  const GreetingHeader({
    required this.fullName,
    this.now,
    super.key,
  });

  final String fullName;
  final DateTime? now;

  String get _firstName {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return 'Aluno';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String _formattedDate(DateTime date) {
    try {
      return DateFormat("EEEE, d 'de' MMMM", 'pt_BR').format(date);
    } catch (_) {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final reference = now ?? DateTime.now();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Olá, $_firstName!',
          style: AppTextStyles.largeTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: AppSizes.xs),
        Text(
          _formattedDate(reference),
          style: AppTextStyles.subheadline,
        ),
      ],
    );
  }
}

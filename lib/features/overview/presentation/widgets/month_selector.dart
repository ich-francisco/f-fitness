import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';
import 'package:f_fitness/core/widgets/cards/app_card.dart';

/// Seletor de mês (`< Novembro 2026 >`) para o Overview.
class MonthSelector extends StatelessWidget {
  const MonthSelector({
    required this.year,
    required this.month,
    required this.onPrevious,
    required this.onNext,
    super.key,
  });

  final int year;
  final int month;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  String get _monthLabel {
    final date = DateTime(year, month, 1);
    try {
      final raw = DateFormat("MMMM 'de' yyyy", 'pt_BR').format(date);
      return raw[0].toUpperCase() + raw.substring(1);
    } catch (_) {
      return '${month.toString().padLeft(2, '0')}/$year';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.sm,
        vertical: AppSizes.xs,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onPrevious,
            icon: const Icon(
              CupertinoIcons.chevron_back,
              color: AppColors.primary,
              size: 20,
            ),
            tooltip: 'Mês anterior',
          ),
          Expanded(
            child: Text(
              _monthLabel,
              style: AppTextStyles.headline,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            onPressed: onNext,
            icon: const Icon(
              CupertinoIcons.chevron_forward,
              color: AppColors.primary,
              size: 20,
            ),
            tooltip: 'Próximo mês',
          ),
        ],
      ),
    );
  }
}

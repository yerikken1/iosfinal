import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../services/analytics_service.dart';

/// A donut of the selected categories; tap a slice to see its figures.
class CategoryDonutChart extends StatefulWidget {
  const CategoryDonutChart({
    super.key,
    required this.shares,
    required this.total,
    required this.currency,
  });

  /// Only the selected categories, each with its percent of [total].
  final List<CategoryShare> shares;
  final double total;
  final String currency;

  @override
  State<CategoryDonutChart> createState() => _CategoryDonutChartState();
}

class _CategoryDonutChartState extends State<CategoryDonutChart> {
  /// Slices smaller than this percent get no label, so labels never overlap.
  static const double _minLabelPercent = 7;

  int _touchedIndex = -1;

  void _onTouch(FlTouchEvent event, PieTouchResponse? response) {
    final index = response?.touchedSection?.touchedSectionIndex ?? -1;
    final next = event.isInterestedForInteractions ? index : -1;
    if (next != _touchedIndex) {
      setState(() => _touchedIndex = next);
    }
  }

  List<PieChartSectionData> _sections() {
    return [
      for (var i = 0; i < widget.shares.length; i++)
        PieChartSectionData(
          value: widget.shares[i].amount,
          color: widget.shares[i].category.color,
          radius: i == _touchedIndex
              ? AppConstants.donutTouchedRadius
              : AppConstants.donutRadius,
          showTitle: widget.shares[i].percent >= _minLabelPercent,
          title: formatPercent(widget.shares[i].percent),
          titleStyle: AppTextStyles.caption.copyWith(
            color: AppColors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final touched = _touchedIndex >= 0 && _touchedIndex < widget.shares.length
        ? widget.shares[_touchedIndex]
        : null;

    return SizedBox(
      height: AppConstants.donutHeight,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sections: _sections(),
              centerSpaceRadius: AppConstants.donutCenterSpace,
              sectionsSpace: 2,
              pieTouchData: PieTouchData(touchCallback: _onTouch),
            ),
          ),
          IgnorePointer(
            child: SizedBox(
              width: AppConstants.donutCenterSpace * 1.7,
              child: _CenterLabel(
                title: touched == null
                    ? 'Σ'
                    : AppStrings.categoryTitle(touched.category),
                amount: formatMoney(
                  touched?.amount ?? widget.total,
                  currency: widget.currency,
                ),
                detail: touched == null ? null : formatPercent(touched.percent),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CenterLabel extends StatelessWidget {
  const _CenterLabel({required this.title, required this.amount, this.detail});

  final String title;
  final String amount;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: AppTextStyles.caption.copyWith(color: muted),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(amount, style: AppTextStyles.amount),
        ),
        if (detail != null)
          Text(detail!, style: AppTextStyles.caption.copyWith(color: muted)),
      ],
    );
  }
}

import 'package:easy_localization/easy_localization.dart';
import 'package:selfprivacy/ui/molecules/charts/generic_line_chart.dart';
import 'package:selfprivacy/utils/extensions/iterables.dart';

class MemoryChart extends GenericLineChart {
  const MemoryChart({
    required super.data,
    required super.period,
    this.isSwap = false,
    super.key,
  });

  final bool isSwap;

  @override
  String screenReaderDescription(final String languageCode) {
    final values = data.first;
    final lastValue = values.last.value;

    final averageUsage =
        values.map((final e) => e.value).getSum() / data.length;
    final maxUsage = values.map((final e) => e.value).getMax();
    final maxUsageTime =
        values.firstWhere((final e) => e.value == maxUsage).time;

    final labelKey = isSwap
        ? 'resource_chart.swap_chart_screen_reader_explanation'
        : 'resource_chart.memory_chart_screen_reader_explanation';

    final label = labelKey.tr(
      namedArgs: {
        'period': 'resource_chart.${period.name}'.tr(),
        'lastValue': lastValue.toStringAsFixed(1),
        'averageUsage': averageUsage.toStringAsFixed(1),
        'maxUsage': maxUsage.toStringAsFixed(1),
        'maxUsageTime':
            DateFormat('HH:mm dd MMMM', languageCode).format(maxUsageTime),
      },
    );

    return label;
  }
}

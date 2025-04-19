import 'dart:math';

import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:selfprivacy/logic/models/disk_size.dart';
import 'package:selfprivacy/logic/models/metrics.dart';
import 'package:selfprivacy/ui/molecules/charts/generic_line_chart.dart';
import 'package:selfprivacy/utils/extensions/iterables.dart';

class NetworkChart extends GenericLineChart {
  const NetworkChart({
    required super.data,
    required super.period,
    super.key,
  });

  @override
  bool get showRightTitle => true;
  List<TimeSeriesData> get dataIn => data[0];
  List<TimeSeriesData> get dataOut => data[1];

  @override
  String screenReaderDescription(final String languageCode) {
    final lastValueIn = dataIn.last.value;
    final lastValueOut = dataOut.last.value;

    final averageUsageIn =
        dataIn.map((final e) => e.value).getSum() / dataIn.length;
    final averageUsageOut =
        dataOut.map((final e) => e.value).getSum() / dataOut.length;

    final maxUsageIn = dataIn.map((final e) => e.value).getMax();
    final maxUsageOut = dataOut.map((final e) => e.value).getMax();

    final maxUsageTimeIn =
        dataIn.firstWhere((final e) => e.value == maxUsageIn).time;
    final maxUsageTimeOut =
        dataOut.firstWhere((final e) => e.value == maxUsageOut).time;

    final label = 'resource_chart.network_chart_screen_reader_explanation'.tr(
      namedArgs: {
        'period': 'resource_chart.${period.name}'.tr(),
        'lastValueIn': DiskSize(byte: lastValueIn.toInt()).toString(),
        'lastValueOut': DiskSize(byte: lastValueOut.toInt()).toString(),
        'averageUsageIn': DiskSize(byte: averageUsageIn.toInt()).toString(),
        'averageUsageOut': DiskSize(byte: averageUsageOut.toInt()).toString(),
        'maxUsageIn': DiskSize(byte: maxUsageIn.toInt()).toString(),
        'maxUsageOut': DiskSize(byte: maxUsageOut.toInt()).toString(),
        'maxUsageTimeIn':
            DateFormat('HH:mm dd MMMM', languageCode).format(maxUsageTimeIn),
        'maxUsageTimeOut':
            DateFormat('HH:mm dd MMMM', languageCode).format(maxUsageTimeOut),
      },
    );

    return label;
  }

  @override
  double getMaxY() =>
      [
        ...dataIn.map((final e) => e.value),
        ...dataOut.map((final e) => e.value),
      ].reduce(max) *
      1.2;

  @override
  LineTooltipItem generateTooltipItem({
    required final bool timeShown,
    required final DateTime date,
    required final double value,
    required final LineBarSpot spot,
    required final BuildContext context,
  }) =>
      LineTooltipItem(
        '${timeShown ? '' : DateFormat('HH:mm dd.MM.yyyy').format(date)} '
        '${spot.barIndex == 0 ? 'resource_chart.in'.tr() : 'resource_chart.out'.tr()} '
        '${DiskSize(byte: value.toInt()).toString()}',
        TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
          fontWeight: FontWeight.bold,
        ),
      );

  @override
  String getRightTitle(final double value) =>
      DiskSize(byte: value.toInt()).toString();
}

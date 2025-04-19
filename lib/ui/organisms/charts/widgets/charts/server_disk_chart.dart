import 'package:flutter/material.dart';
import 'package:selfprivacy/logic/cubit/metrics/metrics_cubit.dart';
import 'package:selfprivacy/logic/models/metrics.dart';
import 'package:selfprivacy/ui/molecules/charts/disk_charts.dart';
import 'package:selfprivacy/ui/organisms/charts/widgets/charts/server_chart.dart';

class ServerDiskChart extends ServerChart {
  const ServerDiskChart({
    required super.state,
    required this.disksGraphData,
    super.key,
  });

  final List<DiskGraphData> disksGraphData;

  @override
  Widget chartBuilder(final BuildContext context, final MetricsLoaded state) =>
      DiskChart(
        diskData: disksGraphData,
        period: state.period,
      );
}

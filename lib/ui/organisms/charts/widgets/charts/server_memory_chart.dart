import 'package:flutter/material.dart';
import 'package:selfprivacy/logic/cubit/metrics/metrics_cubit.dart';
import 'package:selfprivacy/ui/molecules/charts/memory_chart.dart';
import 'package:selfprivacy/ui/organisms/charts/widgets/charts/server_chart.dart';

class ServerMemoryChart extends ServerChart {
  const ServerMemoryChart({required super.state, super.key});

  @override
  Widget chartBuilder(final BuildContext context, final MetricsLoaded state) =>
      MemoryChart(
        data: [state.memoryMetrics!.overallMetrics],
        period: state.period,
      );
}

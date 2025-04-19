import 'package:flutter/material.dart';
import 'package:selfprivacy/logic/cubit/metrics/metrics_cubit.dart';
import 'package:selfprivacy/ui/molecules/charts/cpu_chart.dart';
import 'package:selfprivacy/ui/organisms/charts/widgets/charts/server_chart.dart';

class ServerCpuChart extends ServerChart {
  const ServerCpuChart({required super.state, super.key});

  @override
  Widget chartBuilder(final BuildContext context, final MetricsLoaded state) =>
      CpuChart(
        data: [state.metrics.cpu],
        period: state.period,
      );
}

import 'package:flutter/material.dart';
import 'package:selfprivacy/logic/cubit/metrics/metrics_cubit.dart';
import 'package:selfprivacy/ui/molecules/charts/network_charts.dart';
import 'package:selfprivacy/ui/organisms/charts/widgets/charts/server_chart.dart';

class ServerBandwidthChart extends ServerChart {
  const ServerBandwidthChart({super.state, super.key});

  @override
  Widget chartBuilder(final BuildContext context, final MetricsLoaded state) {
    final ppsIn = state.metrics.bandwidthIn;
    final ppsOut = state.metrics.bandwidthOut;

    return NetworkChart(
      data: [ppsIn, ppsOut],
      period: state.period,
    );
  }
}

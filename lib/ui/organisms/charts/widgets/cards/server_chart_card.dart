import 'package:flutter/material.dart';
import 'package:selfprivacy/logic/cubit/metrics/metrics_cubit.dart';
import 'package:selfprivacy/ui/molecules/cards/chart_card.dart';
import 'package:selfprivacy/ui/organisms/charts/widgets/charts/server_chart.dart';

abstract class ServerChartCard extends StatelessWidget {
  const ServerChartCard({
    required this.state,
    required this.isLoading,
    super.key,
  });

  final MetricsLoaded? state;
  final bool isLoading;
  String get title;
  ServerChart get chart;
  List<Widget> buildTrailing(final BuildContext context) => const [];
  List<Widget> buildLegend(final BuildContext context) => const [];

  @override
  Widget build(final BuildContext context) => ChartCard(
        title: title,
        chart: chart,
        isLoading: isLoading,
        legendItems: buildLegend(context),
        trailing: buildTrailing(context),
      );
}

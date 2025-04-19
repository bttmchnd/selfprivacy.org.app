import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:selfprivacy/ui/atoms/chart_elements/legend.dart';
import 'package:selfprivacy/ui/organisms/charts/widgets/cards/server_chart_card.dart';
import 'package:selfprivacy/ui/organisms/charts/widgets/charts/server_bandwidth_chart.dart';
import 'package:selfprivacy/ui/organisms/charts/widgets/charts/server_chart.dart';

class BandwidthChartCard extends ServerChartCard {
  const BandwidthChartCard({
    required super.state,
    required super.isLoading,
    super.key,
  });

  @override
  String get title => 'resource_chart.network_title'.tr();

  @override
  ServerChart get chart => ServerBandwidthChart(state: state);

  @override
  List<Widget> buildLegend(final BuildContext context) => [
        Legend(
          color: Theme.of(context).colorScheme.primary,
          text: 'resource_chart.in'.tr(),
        ),
        Legend(
          color: Theme.of(context).colorScheme.tertiary,
          text: 'resource_chart.out'.tr(),
        ),
      ];
}

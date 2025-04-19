import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:selfprivacy/ui/organisms/charts/widgets/cards/server_chart_card.dart';
import 'package:selfprivacy/ui/organisms/charts/widgets/charts/server_chart.dart';
import 'package:selfprivacy/ui/organisms/charts/widgets/charts/server_memory_chart.dart';
import 'package:selfprivacy/ui/router/router.dart';

class MemoryChartCard extends ServerChartCard {
  const MemoryChartCard({
    required super.state,
    required super.isLoading,
    super.key,
  });

  @override
  String get title => 'resource_chart.memory'.tr();

  @override
  ServerChart get chart => ServerMemoryChart(state: state);

  @override
  List<Widget> buildTrailing(final BuildContext context) => [
        ListTile(
          title: Text('resource_chart.view_usage_by_service'.tr()),
          leading: Icon(
            Icons.area_chart_outlined,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          onTap: () {
            context.pushRoute(
              const MemoryUsageByServiceRoute(),
            );
          },
          enabled: !isLoading,
        ),
      ];
}

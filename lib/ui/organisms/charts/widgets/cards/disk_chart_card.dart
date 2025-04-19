import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:selfprivacy/logic/bloc/volumes/volumes_bloc.dart';
import 'package:selfprivacy/logic/cubit/metrics/metrics_cubit.dart';
import 'package:selfprivacy/logic/models/metrics.dart';
import 'package:selfprivacy/theming/harmonized_basic_colors.dart';
import 'package:selfprivacy/ui/atoms/chart_elements/legend.dart';
import 'package:selfprivacy/ui/organisms/charts/widgets/cards/server_chart_card.dart';
import 'package:selfprivacy/ui/organisms/charts/widgets/charts/server_chart.dart';
import 'package:selfprivacy/ui/organisms/charts/widgets/charts/server_disk_chart.dart';

class DiskChartCard extends StatelessWidget {
  const DiskChartCard({
    required this.state,
    required this.isLoading,
    super.key,
  });
  final MetricsLoaded? state;
  final bool isLoading;

  @override
  Widget build(final BuildContext context) {
    final data = getDisksGraphData(context, state);
    return _DiskChartCard(
      state: state,
      isLoading: isLoading,
      diskGraphData: data,
    );
  }

  List<DiskGraphData> getDisksGraphData(
    final BuildContext context,
    final MetricsLoaded? state,
  ) {
    final diskData = state?.diskMetrics?.diskMetrics;

    if (diskData == null) {
      return [];
    }

    final List<DiskGraphData> res = [];
    final colors = getGraphColors(context, diskData.keys.length);

    for (final entry in diskData.entries) {
      res.add(
        DiskGraphData(
          volume: context
              .read<VolumesBloc>()
              .state
              .getVolume(entry.key.split('/').last),
          color: colors[diskData.keys.toList().indexOf(entry.key)],
          diskData: entry.value,
          originalId: entry.key,
        ),
      );
    }

    return res;
  }
}

class _DiskChartCard extends ServerChartCard {
  const _DiskChartCard({
    required super.state,
    required super.isLoading,
    required this.diskGraphData,
  });

  final List<DiskGraphData> diskGraphData;

  @override
  String get title => 'resource_chart.disk_title'.tr();

  @override
  ServerChart get chart =>
      ServerDiskChart(state: state, disksGraphData: diskGraphData);

  @override
  List<Widget> buildLegend(final BuildContext context) => [
        ...diskGraphData.map(
          (final disk) => Legend(
            color: disk.color,
            text: disk.volume.displayName,
          ),
        ),
      ];
}

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:selfprivacy/logic/common_enum/common_enum.dart';
import 'package:selfprivacy/logic/cubit/metrics/metrics_cubit.dart';
import 'package:selfprivacy/logic/cubit/server_installation/server_installation_cubit.dart';
import 'package:selfprivacy/ui/atoms/cards/filled_card.dart';
import 'package:selfprivacy/ui/molecules/buttons/period_selector.dart';
import 'package:selfprivacy/ui/organisms/charts/widgets/cards/bandwidth_chart_card.dart';
import 'package:selfprivacy/ui/organisms/charts/widgets/cards/cpu_chart_card.dart';
import 'package:selfprivacy/ui/organisms/charts/widgets/cards/disk_chart_card.dart';
import 'package:selfprivacy/ui/organisms/charts/widgets/cards/memory_chart_card.dart';
import 'package:selfprivacy/ui/organisms/charts/widgets/cards/swap_chart_card.dart';

class ServerCharts extends StatelessWidget {
  const ServerCharts({super.key});

  @override
  Widget build(final BuildContext context) {
    final MetricsCubit cubit = context.watch<MetricsCubit>();
    final Period period = cubit.state.period;
    final MetricsState state = cubit.state;

    switch (state) {
      case MetricsLoading():
        return Column(
          children: [
            PeriodSelector(
              key: const ValueKey('period_selector'),
              period: period,
              onChange: cubit.changePeriod,
            ),
            const Gap(8),
            const CpuChartCard(
              key: ValueKey('cpu_chart_card'),
              state: null,
              isLoading: true,
            ),
            const Gap(8),
            const MemoryChartCard(
              key: ValueKey('memory_chart_card'),
              state: null,
              isLoading: true,
            ),
            const Gap(8),
            const SwapChartCard(
              key: ValueKey('swap_chart_card'),
              state: null,
              isLoading: true,
            ),
            const Gap(8),
            const BandwidthChartCard(
              key: ValueKey('bandwidth_chart_card'),
              state: null,
              isLoading: true,
            ),
            const Gap(8),
            const DiskChartCard(
              key: ValueKey('disk_chart_card'),
              state: null,
              isLoading: true,
            ),
            const Gap(8),
          ],
        );

      case MetricsLoaded():
        return Column(
          children: [
            PeriodSelector(
              key: const ValueKey('period_selector'),
              period: period,
              onChange: cubit.changePeriod,
            ),
            const Gap(8),
            CpuChartCard(
              key: const ValueKey('cpu_chart_card'),
              isLoading: false,
              state: state,
            ),
            const Gap(8),
            if (state.memoryMetrics != null) ...[
              MemoryChartCard(
                key: const ValueKey('memory_chart_card'),
                isLoading: false,
                state: state,
              ),
              const Gap(8),
              SwapChartCard(
                key: const ValueKey('swap_chart_card'),
                state: state,
                isLoading: false,
              ),
              const Gap(8),
            ],
            BandwidthChartCard(
              key: const ValueKey('bandwidth_chart_card'),
              state: state,
              isLoading: false,
            ),
            if (state.diskMetrics != null) ...[
              DiskChartCard(
                key: const ValueKey('disk_chart_card'),
                state: state,
                isLoading: false,
              ),
              const Gap(8),
            ],
          ],
        );

      case MetricsUnsupported():
        return FilledCard(
          clipped: false,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'resource_chart.unsupported'.tr(),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        );
    }
  }
}

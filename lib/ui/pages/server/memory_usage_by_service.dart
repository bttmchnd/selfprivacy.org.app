import 'package:auto_route/auto_route.dart';
import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:selfprivacy/logic/bloc/services/services_bloc.dart';
import 'package:selfprivacy/logic/common_enum/common_enum.dart';
import 'package:selfprivacy/logic/cubit/metrics/metrics_cubit.dart';
import 'package:selfprivacy/logic/models/disk_size.dart';
import 'package:selfprivacy/ui/atoms/icons/brand_icons.dart';
import 'package:selfprivacy/ui/layouts/brand_hero_screen.dart';
import 'package:selfprivacy/ui/molecules/buttons/period_selector.dart';
import 'package:selfprivacy/ui/molecules/placeholders/empty_page_placeholder.dart';
import 'package:selfprivacy/ui/router/router.dart';
import 'package:skeletonizer/skeletonizer.dart';

@RoutePage()
class MemoryUsageByServicePage extends StatelessWidget {
  const MemoryUsageByServicePage({super.key});

  @override
  Widget build(final BuildContext context) => BlocProvider(
        create: (final context) => MetricsCubit()..restart(),
        child: const _MemoryUsageByServiceContents(),
      );
}

class _MemoryUsageByServiceContents extends StatelessWidget {
  const _MemoryUsageByServiceContents();

  @override
  Widget build(final BuildContext context) {
    final MetricsCubit cubit = context.watch<MetricsCubit>();
    final Period period = cubit.state.period;
    final MetricsState state = cubit.state;

    switch (state) {
      case MetricsLoaded():
        if (state.memoryMetrics == null) {
          continue error;
        }
        // For each service, get average and max usages
        final averageUsageByServices =
            state.memoryMetrics!.averageMetricsByService;
        final maxUsageByServices = state.memoryMetrics!.maxMetricsByService;

        return BrandHeroScreen(
          heroTitle: 'resource_chart.memory'.tr(),
          children: [
            PeriodSelector(
              period: period,
              onChange: cubit.changePeriod,
            ),
            for (final slice in averageUsageByServices.keys.sorted())
              ServiceMemoryConsumptionTile(
                averageUsage:
                    DiskSize(byte: averageUsageByServices[slice]?.toInt() ?? 0),
                maxUsage:
                    DiskSize(byte: maxUsageByServices[slice]?.toInt() ?? 0),
                slice: slice,
              ),
          ],
        );

      error:
      case MetricsUnsupported():
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 32.0),
            child: EmptyPagePlaceholder(
              title: 'basis.error'.tr(),
              description: 'resource_chart.failed_to_load_memory_metrics'.tr(),
              iconData: Icons.error_outline_outlined,
            ),
          ),
        );

      case MetricsLoading():
        final servicesCount =
            context.read<ServicesBloc>().state.services.length;

        return BrandHeroScreen(
          heroTitle: 'resource_chart.memory'.tr(),
          children: [
            PeriodSelector(
              period: period,
              onChange: cubit.changePeriod,
            ),
            if (servicesCount < 1)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 32.0),
                  child: CircularProgressIndicator(),
                ),
              )
            else
              for (int i = 0; i < servicesCount + 2; i++)
                const Skeletonizer(
                  enabled: true,
                  enableSwitchAnimation: true,
                  child: ServiceMemoryConsumptionTile.fake(),
                ),
          ],
        );
    }
  }
}

class ServiceMemoryConsumptionTile extends StatelessWidget {
  const ServiceMemoryConsumptionTile({
    required this.averageUsage,
    required this.maxUsage,
    required this.slice,
    super.key,
  });

  const ServiceMemoryConsumptionTile.fake({
    super.key,
    this.averageUsage = const DiskSize(byte: 10),
    this.maxUsage = const DiskSize(byte: 10),
    this.slice = 'system',
  });

  final DiskSize averageUsage;
  final DiskSize maxUsage;
  final String slice;

  @override
  Widget build(final BuildContext context) {
    String? serviceName;
    Widget? icon;
    VoidCallback? onTap;

    switch (slice) {
      case 'system':
        serviceName = 'resource_chart.system'.tr();
        icon = const Icon(BrandIcons.server);
        break;
      case 'user':
        serviceName = 'resource_chart.ssh_users'.tr();
        icon = const Icon(BrandIcons.terminal);
        break;
      default:
        final service = context
            .read<ServicesBloc>()
            .state
            .getServiceById(slice.replaceAll('_', '-'));
        serviceName = service?.displayName ?? slice;

        icon = service?.svgIcon != null
            ? SvgPicture.string(
                service!.svgIcon,
                width: 22.0,
                height: 24.0,
                colorFilter: ColorFilter.mode(
                  Theme.of(context).colorScheme.onSurface,
                  BlendMode.srcIn,
                ),
              )
            : const Icon(BrandIcons.box);
        if (service != null) {
          onTap = () {
            context.pushRoute(ServiceRoute(serviceId: service.id));
          };
        }
        break;
    }

    if (serviceName == slice && averageUsage.byte == 0 && maxUsage.byte == 0) {
      return const SizedBox.shrink();
    }

    return ListTile(
      title: Text(serviceName),
      subtitle: Text(
        'resource_chart.ram_usage'.tr(
          namedArgs: {
            'average': averageUsage.toString(),
            'max': maxUsage.toString(),
          },
        ),
      ),
      dense: true,
      leading: icon,
      onTap: onTap,
    );
  }
}

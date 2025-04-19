import 'package:easy_localization/easy_localization.dart';
import 'package:selfprivacy/ui/organisms/charts/widgets/cards/server_chart_card.dart';
import 'package:selfprivacy/ui/organisms/charts/widgets/charts/server_chart.dart';
import 'package:selfprivacy/ui/organisms/charts/widgets/charts/server_cpu_chart.dart';

class CpuChartCard extends ServerChartCard {
  const CpuChartCard({
    required super.state,
    required super.isLoading,
    super.key,
  });

  @override
  String get title => 'resource_chart.cpu_title'.tr();

  @override
  ServerChart get chart => ServerCpuChart(state: state);
}

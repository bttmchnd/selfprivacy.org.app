import 'package:easy_localization/easy_localization.dart';
import 'package:selfprivacy/ui/organisms/charts/widgets/cards/server_chart_card.dart';
import 'package:selfprivacy/ui/organisms/charts/widgets/charts/server_chart.dart';
import 'package:selfprivacy/ui/organisms/charts/widgets/charts/server_swap_chart.dart';

class SwapChartCard extends ServerChartCard {
  const SwapChartCard({
    required super.state,
    required super.isLoading,
    super.key,
  });

  @override
  String get title => 'resource_chart.swap_usage'.tr();

  @override
  ServerChart get chart => ServerSwapChart(state: state);
}

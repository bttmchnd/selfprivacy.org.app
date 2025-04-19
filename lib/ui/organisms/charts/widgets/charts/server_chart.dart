import 'package:flutter/material.dart';
import 'package:selfprivacy/logic/cubit/metrics/metrics_cubit.dart';
import 'package:selfprivacy/utils/extensions/integer.dart';

abstract class ServerChart extends StatelessWidget {
  const ServerChart({required this.state, super.key});

  final MetricsLoaded? state;
  Widget chartBuilder(final BuildContext context, final MetricsLoaded state);

  @override
  Widget build(final BuildContext context) => AnimatedSize(
        duration: 420.ms,
        alignment: Alignment.topCenter,
        child: state == null
            ? const SizedBox.shrink()
            : SizedBox(
                height: 200,
                child: chartBuilder(
                  context,
                  state!,
                ),
              ),
      );
}

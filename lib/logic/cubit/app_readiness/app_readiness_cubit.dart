import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:selfprivacy/config/get_it_config.dart';
import 'package:selfprivacy/logic/get_it/resources_model.dart';
import 'package:selfprivacy/logic/models/hive/server.dart';

part 'app_readiness_state.dart';

class AppReadinessCubit extends Cubit<AppReadinessState> {
  AppReadinessCubit() : super(NoServer()) {
    _resources = getIt<ResourcesModel>();

    _resources?.statusStream.listen(
      (_) => emit(getAppReadinessState(_resources!)),
    );

    emit(getAppReadinessState(_resources!));
  }

  static AppReadinessState getAppReadinessState(
    final ResourcesModel resources,
  ) {
    if (resources.servers.isNotEmpty) {
      final Server server = resources.servers.first;
      return ServerConfigured(server);
    }
    return NoServer();
  }

  ResourcesModel? _resources;
}

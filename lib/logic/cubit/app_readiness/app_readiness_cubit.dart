import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:selfprivacy/config/get_it_config.dart';
import 'package:selfprivacy/logic/get_it/resources_model.dart';
import 'package:selfprivacy/logic/models/hive/server.dart';

part 'app_readiness_state.dart';

class AppReadinessCubit extends Cubit<AppReadinessState> {
  AppReadinessCubit() : super(NoServer()) {
    _api = getIt<ApiConnectionRepository>();
    _resources = getIt<ResourcesModel>();

    _resources?.statusStream.listen(
      (_) => emit(getAppReadinessState(_resources!, _api!)),
    );
    _api?.connectionStatusStream.listen(
      (_) => emit(getAppReadinessState(_resources!, _api!)),
    );

    emit(getAppReadinessState(_resources!, _api!));
  }

  static AppReadinessState getAppReadinessState(
    final ResourcesModel resources,
    final ApiConnectionRepository api,
  ) {
    if (resources.servers.isEmpty) {
      return NoServer();
    }
    if (api.connectionStatus == ConnectionStatus.connected) {
      return ServerConnected(resources.servers.first);
    } else {
      return ServerConfigured(resources.servers.first);
    }
  }

  ResourcesModel? _resources;
  ApiConnectionRepository? _api;
}

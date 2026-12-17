import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wristern_app/features/admin/dashboard/models/dashboard_model.dart';
import 'package:wristern_app/features/admin/dashboard/repositories/dashboard_repository.dart';

class DashboardViewModel extends AsyncNotifier<DashboardModel> {
  late DashboardRepository _repository;

  @override
  Future<DashboardModel> build() async {
    _repository = DashboardRepository();

    return await _repository.getDashboardData();
  }

  Future<void> refreshDashboard() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() => _repository.getDashboardData());
  }
}

final dashboardViewModelProvider =
    AsyncNotifierProvider<DashboardViewModel, DashboardModel>(
      DashboardViewModel.new,
    );

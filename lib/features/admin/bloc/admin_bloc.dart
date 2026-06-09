import 'package:flutter_bloc/flutter_bloc.dart';
import '../repositories/admin_repository.dart';
import 'admin_event.dart';
import 'admin_state.dart';

class AdminBloc extends Bloc<AdminEvent, AdminState> {
  final AdminRepository repository;

  AdminBloc({required this.repository}) : super(AdminInitial()) {
    on<FetchAdminDashboard>(_onFetchAdminDashboard);
    on<FetchQuarantineList>(_onFetchQuarantineList);
    on<FetchLedgerData>(_onFetchLedgerData);
    on<BanWorker>(_onBanWorker);
  }

  Future<void> _onFetchAdminDashboard(FetchAdminDashboard event, Emitter<AdminState> emit) async {
    emit(AdminLoading());
    try {
      final data = await repository.getGlobalNetworkStats();
      emit(AdminDashboardLoaded(
        totalFlops: data['totalFlops'],
        avgTemperature: data['avgTemperature'],
        activeNodes: data['activeNodes'],
      ));
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }

  Future<void> _onFetchQuarantineList(FetchQuarantineList event, Emitter<AdminState> emit) async {
    emit(AdminLoading());
    try {
      final list = await repository.getQuarantinedWorkers();
      emit(AdminQuarantineLoaded(quarantinedWorkers: list));
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }

  Future<void> _onFetchLedgerData(FetchLedgerData event, Emitter<AdminState> emit) async {
    emit(AdminLoading());
    try {
      final data = await repository.getLedgerAndQueueData();
      emit(AdminLedgerLoaded(
        pendingSimulations: data['pendingSimulations'],
        ledgerMovements: List<Map<String, dynamic>>.from(data['ledgerMovements']),
      ));
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }

  Future<void> _onBanWorker(BanWorker event, Emitter<AdminState> emit) async {
    try {
      await repository.banWorker(event.workerId);
      // Reload quarantine list after ban
      add(FetchQuarantineList());
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }
}

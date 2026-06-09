import 'package:flutter_bloc/flutter_bloc.dart';
import '../repositories/provider_repository.dart';
import 'provider_event.dart';
import 'provider_state.dart';

class ProviderBloc extends Bloc<ProviderEvent, ProviderState> {
  final ProviderRepository repository;

  ProviderBloc({required this.repository}) : super(ProviderInitial()) {
    on<FetchDashboardData>(_onFetchDashboardData);
    on<FetchEarningsHistory>(_onFetchEarningsHistory);
    on<FetchWithdrawalData>(_onFetchWithdrawalData);
    on<RequestWithdrawal>(_onRequestWithdrawal);
  }

  Future<void> _onFetchDashboardData(FetchDashboardData event, Emitter<ProviderState> emit) async {
    emit(ProviderLoading());
    try {
      final data = await repository.getDashboardData(event.workerId);
      emit(ProviderDashboardLoaded(
        isOnline: data['isOnline'],
        gpuTemp: data['gpuTemp'],
        gpuLoad: data['gpuLoad'],
        completedJobs24h: data['completedJobs24h'],
        pendingEarnings: data['pendingEarnings'],
        confirmedEarnings: data['confirmedEarnings'],
      ));
    } catch (e) {
      emit(ProviderError(e.toString()));
    }
  }

  Future<void> _onFetchEarningsHistory(FetchEarningsHistory event, Emitter<ProviderState> emit) async {
    emit(ProviderLoading());
    try {
      final data = await repository.getEarningsHistory(event.workerId);
      emit(ProviderEarningsLoaded(
        earningsHistory: List<Map<String, dynamic>>.from(data['history']),
        monthlyStats: List<double>.from(data['monthly_stats']),
      ));
    } catch (e) {
      emit(ProviderError(e.toString()));
    }
  }

  Future<void> _onFetchWithdrawalData(FetchWithdrawalData event, Emitter<ProviderState> emit) async {
    emit(ProviderLoading());
    try {
      final data = await repository.getWithdrawalData(event.workerId);
      emit(ProviderWithdrawalLoaded(
        withdrawableBalance: data['withdrawableBalance'],
        withdrawalHistory: List<Map<String, dynamic>>.from(data['history']),
      ));
    } catch (e) {
      emit(ProviderError(e.toString()));
    }
  }

  Future<void> _onRequestWithdrawal(RequestWithdrawal event, Emitter<ProviderState> emit) async {
    emit(ProviderWithdrawalRequested());
    try {
      final success = await repository.requestWithdrawal(
        event.workerId, event.amount, event.network, event.walletAddress
      );
      if (success) {
        emit(ProviderWithdrawalSuccess());
        // Başarıdan sonra listeyi yenile
        add(FetchWithdrawalData(workerId: event.workerId));
      } else {
        emit(const ProviderError('Çekim talebi başarısız oldu.'));
      }
    } catch (e) {
      emit(ProviderError(e.toString()));
    }
  }
}

import 'package:equatable/equatable.dart';

abstract class ProviderState extends Equatable {
  const ProviderState();
  
  @override
  List<Object?> get props => [];
}

class ProviderInitial extends ProviderState {}

class ProviderLoading extends ProviderState {}

class ProviderDashboardLoaded extends ProviderState {
  final bool isOnline;
  final double gpuTemp;
  final double gpuLoad;
  final int completedJobs24h;
  final double pendingEarnings;
  final double confirmedEarnings;

  const ProviderDashboardLoaded({
    required this.isOnline,
    required this.gpuTemp,
    required this.gpuLoad,
    required this.completedJobs24h,
    required this.pendingEarnings,
    required this.confirmedEarnings,
  });

  @override
  List<Object?> get props => [isOnline, gpuTemp, gpuLoad, completedJobs24h, pendingEarnings, confirmedEarnings];
}

class ProviderEarningsLoaded extends ProviderState {
  final List<Map<String, dynamic>> earningsHistory;
  final List<double> monthlyStats;

  const ProviderEarningsLoaded({required this.earningsHistory, required this.monthlyStats});

  @override
  List<Object?> get props => [earningsHistory, monthlyStats];
}

class ProviderWithdrawalLoaded extends ProviderState {
  final double withdrawableBalance;
  final List<Map<String, dynamic>> withdrawalHistory;

  const ProviderWithdrawalLoaded({required this.withdrawableBalance, required this.withdrawalHistory});

  @override
  List<Object?> get props => [withdrawableBalance, withdrawalHistory];
}

class ProviderWithdrawalRequested extends ProviderState {}
class ProviderWithdrawalSuccess extends ProviderState {}

class ProviderError extends ProviderState {
  final String message;
  const ProviderError(this.message);
  @override
  List<Object?> get props => [message];
}

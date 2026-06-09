import 'package:equatable/equatable.dart';

abstract class ProviderEvent extends Equatable {
  const ProviderEvent();

  @override
  List<Object?> get props => [];
}

class FetchDashboardData extends ProviderEvent {
  final String workerId;
  const FetchDashboardData({required this.workerId});
  @override
  List<Object?> get props => [workerId];
}

class FetchEarningsHistory extends ProviderEvent {
  final String workerId;
  const FetchEarningsHistory({required this.workerId});
  @override
  List<Object?> get props => [workerId];
}

class FetchWithdrawalData extends ProviderEvent {
  final String workerId;
  const FetchWithdrawalData({required this.workerId});
  @override
  List<Object?> get props => [workerId];
}

class RequestWithdrawal extends ProviderEvent {
  final String workerId;
  final double amount;
  final String network;
  final String walletAddress;

  const RequestWithdrawal({
    required this.workerId,
    required this.amount,
    required this.network,
    required this.walletAddress,
  });

  @override
  List<Object?> get props => [workerId, amount, network, walletAddress];
}

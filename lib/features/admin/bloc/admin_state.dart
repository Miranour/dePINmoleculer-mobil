import 'package:equatable/equatable.dart';

abstract class AdminState extends Equatable {
  const AdminState();

  @override
  List<Object?> get props => [];
}

class AdminInitial extends AdminState {}

class AdminLoading extends AdminState {}

class AdminDashboardLoaded extends AdminState {
  final double totalFlops;
  final double avgTemperature;
  final int activeNodes;

  const AdminDashboardLoaded({
    required this.totalFlops,
    required this.avgTemperature,
    required this.activeNodes,
  });

  @override
  List<Object?> get props => [totalFlops, avgTemperature, activeNodes];
}

class AdminQuarantineLoaded extends AdminState {
  final List<Map<String, dynamic>> quarantinedWorkers;

  const AdminQuarantineLoaded({required this.quarantinedWorkers});

  @override
  List<Object?> get props => [quarantinedWorkers];
}

class AdminLedgerLoaded extends AdminState {
  final int pendingSimulations;
  final List<Map<String, dynamic>> ledgerMovements;

  const AdminLedgerLoaded({required this.pendingSimulations, required this.ledgerMovements});

  @override
  List<Object?> get props => [pendingSimulations, ledgerMovements];
}

class AdminError extends AdminState {
  final String message;

  const AdminError(this.message);

  @override
  List<Object?> get props => [message];
}

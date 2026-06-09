import 'package:equatable/equatable.dart';

abstract class AdminEvent extends Equatable {
  const AdminEvent();

  @override
  List<Object?> get props => [];
}

class FetchAdminDashboard extends AdminEvent {}

class FetchQuarantineList extends AdminEvent {}

class FetchLedgerData extends AdminEvent {}

class BanWorker extends AdminEvent {
  final String workerId;
  const BanWorker({required this.workerId});

  @override
  List<Object?> get props => [workerId];
}

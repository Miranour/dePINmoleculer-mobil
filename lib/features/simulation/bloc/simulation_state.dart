import 'package:equatable/equatable.dart';

abstract class SimulationState extends Equatable {
  const SimulationState();
  
  @override
  List<Object?> get props => [];
}

class SimulationInitial extends SimulationState {}

class SimulationRunning extends SimulationState {
  final double progress;
  final double currentEnergy;
  final List<double> energyHistory;

  const SimulationRunning({
    required this.progress, 
    required this.currentEnergy,
    required this.energyHistory,
  });

  @override
  List<Object?> get props => [progress, currentEnergy, energyHistory];
}

class SimulationValidating extends SimulationState {
  final String message;
  const SimulationValidating({required this.message});

  @override
  List<Object?> get props => [message];
}

class SimulationCompleted extends SimulationState {
  final String jobId;
  const SimulationCompleted({required this.jobId});

  @override
  List<Object?> get props => [jobId];
}

class SimulationFailed extends SimulationState {
  final String errorCode;
  final String errorMessage;

  const SimulationFailed({required this.errorCode, required this.errorMessage});

  @override
  List<Object?> get props => [errorCode, errorMessage];
}

class SimulationAborting extends SimulationState {}

class SimulationAborted extends SimulationState {}

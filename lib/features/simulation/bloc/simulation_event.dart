import 'package:equatable/equatable.dart';

abstract class SimulationEvent extends Equatable {
  const SimulationEvent();

  @override
  List<Object?> get props => [];
}

class StartSimulation extends SimulationEvent {
  final String smiles;
  const StartSimulation({required this.smiles});

  @override
  List<Object?> get props => [smiles];
}

class AbortSimulation extends SimulationEvent {
  final String jobId;
  const AbortSimulation({required this.jobId});

  @override
  List<Object?> get props => [jobId];
}

class WebSocketMessageReceived extends SimulationEvent {
  final Map<String, dynamic> data;
  const WebSocketMessageReceived({required this.data});

  @override
  List<Object?> get props => [data];
}

class WebSocketDisconnected extends SimulationEvent {}

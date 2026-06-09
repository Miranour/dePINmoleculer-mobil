import 'dart:async';
import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../repositories/simulation_repository.dart';
import 'simulation_event.dart';
import 'simulation_state.dart';

class SimulationBloc extends Bloc<SimulationEvent, SimulationState> {
  final SimulationRepository repository;
  WebSocketChannel? _channel;
  StreamSubscription? _wsSubscription;
  
  final List<double> _energyHistory = [];
  String? _currentJobId;

  SimulationBloc({required this.repository}) : super(SimulationInitial()) {
    on<StartSimulation>(_onStartSimulation);
    on<AbortSimulation>(_onAbortSimulation);
    on<WebSocketMessageReceived>(_onWebSocketMessageReceived);
    on<WebSocketDisconnected>(_onWebSocketDisconnected);
  }

  Future<void> _onStartSimulation(StartSimulation event, Emitter<SimulationState> emit) async {
    _energyHistory.clear();
    _currentJobId = 'job_${DateTime.now().millisecondsSinceEpoch}';
    
    emit(const SimulationRunning(progress: 0.0, currentEnergy: 0.0, energyHistory: []));

    // Connect to WebSocket (Mock URL, replace with actual DePIN WS url)
    final wsUrl = Uri.parse('ws://localhost:8080/ws/room/$_currentJobId');
    try {
      _channel = WebSocketChannel.connect(wsUrl);
      _wsSubscription = _channel?.stream.listen(
        (message) {
          try {
            final data = jsonDecode(message);
            add(WebSocketMessageReceived(data: data));
          } catch (_) {}
        },
        onError: (_) => add(WebSocketDisconnected()),
        onDone: () => add(WebSocketDisconnected()),
      );
      
      // MOCK DATA GENERATOR: Eğer sunucu yoksa UI testi için sahte veri üret
      _simulateMockDataFlow();
      
    } catch (e) {
      emit(SimulationFailed(errorCode: 'ERR_WS_CONN', errorMessage: 'WebSocket bağlantısı koptu.'));
    }
  }

  void _onWebSocketMessageReceived(WebSocketMessageReceived event, Emitter<SimulationState> emit) {
    final status = event.data['status'];
    final progress = (event.data['progress'] ?? 0).toDouble();
    final errorDetails = event.data['error_details'];
    final energy = (event.data['current_energy'] ?? 0).toDouble();

    if (state is SimulationAborting) return; // İptal ediliyorsa diğer state'leri ezme

    if (status == "RUNNING") {
      if (energy != 0.0) _energyHistory.add(energy);
      // Sadece son 20 veriyi grafikte tutalım
      if (_energyHistory.length > 20) _energyHistory.removeAt(0); 
      
      emit(SimulationRunning(
        progress: progress, 
        currentEnergy: energy, 
        energyHistory: List.from(_energyHistory)
      ));
    } 
    else if (status == "VALIDATING") {
      emit(const SimulationValidating(message: "Sonuçlar DePIN ağı tarafından çapraz doğrulanıyor..."));
    } 
    else if (status == "COMPLETED") {
      _closeWebSocket();
      emit(SimulationCompleted(jobId: event.data['job_id'] ?? _currentJobId));
    } 
    else if (status == "FAILED") {
      _closeWebSocket();
      final code = errorDetails?['code'] ?? 'ERR_UNKNOWN';
      final msg = errorDetails?['message'] ?? 'Bilinmeyen hata';
      emit(SimulationFailed(errorCode: code, errorMessage: msg));
    }
  }

  Future<void> _onAbortSimulation(AbortSimulation event, Emitter<SimulationState> emit) async {
    emit(SimulationAborting());
    final success = await repository.abortSimulation(event.jobId);
    
    _closeWebSocket();
    
    if (success) {
      // Wallet güncellemeleri WalletBloc tarafından dinlenip yapılabilir
      emit(SimulationAborted());
    } else {
      emit(const SimulationFailed(errorCode: 'ERR_ABORT', errorMessage: 'İptal işlemi başarısız.'));
    }
  }

  void _onWebSocketDisconnected(WebSocketDisconnected event, Emitter<SimulationState> emit) {
    // Gerçekte burada reconnect mantığı yazılır
  }

  void _closeWebSocket() {
    _wsSubscription?.cancel();
    _channel?.sink.close();
  }

  @override
  Future<void> close() {
    _closeWebSocket();
    return super.close();
  }

  // Yalnızca test amaçlı, gerçek WS sunucusu çalışmadığında veri üretir.
  void _simulateMockDataFlow() async {
    double prg = 0;
    double enrg = -2.0;
    while(prg < 100 && (_channel != null)) {
      await Future.delayed(const Duration(milliseconds: 500));
      prg += 5;
      enrg -= 0.3;
      if (isClosed || state is SimulationAborting) break;
      
      // Hata senaryosu testi için
      // if (prg == 50) {
      //   add(WebSocketMessageReceived(data: {'status': 'FAILED', 'error_details': {'code': 'ERR_OUT_OF_VRAM', 'message': 'VRAM Limit'}}));
      //   break;
      // }

      if (prg < 100) {
        add(WebSocketMessageReceived(data: {'status': 'RUNNING', 'progress': prg, 'current_energy': enrg}));
      } else {
        add(const WebSocketMessageReceived(data: {'status': 'VALIDATING'}));
        await Future.delayed(const Duration(seconds: 3));
        if (isClosed || state is SimulationAborting) break;
        add(const WebSocketMessageReceived(data: {'status': 'COMPLETED', 'job_id': 'mock_123'}));
      }
    }
  }
}

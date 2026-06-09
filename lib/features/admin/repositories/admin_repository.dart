class AdminRepository {
  Future<Map<String, dynamic>> getGlobalNetworkStats() async {
    await Future.delayed(const Duration(seconds: 1));
    return {
      'totalFlops': 450.5, // PetaFLOPS
      'avgTemperature': 68.4,
      'activeNodes': 1420,
    };
  }

  Future<List<Map<String, dynamic>>> getQuarantinedWorkers() async {
    await Future.delayed(const Duration(seconds: 1));
    return [
      {'worker_id': 'worker_112', 'reason': 'Spot-Check Hatası (%45 Doğruluk)', 'status': 'Karantinada'},
      {'worker_id': 'worker_094', 'reason': 'Geçersiz Donanım İmzası', 'status': 'Kalıcı Ban (Blacklisted)'},
      {'worker_id': 'worker_332', 'reason': 'Sık Ağ Kopması', 'status': 'İnceleniyor'},
    ];
  }

  Future<Map<String, dynamic>> getLedgerAndQueueData() async {
    await Future.delayed(const Duration(seconds: 1));
    return {
      'pendingSimulations': 340,
      'ledgerMovements': [
        {'id': 'tx_88', 'type': 'BLOKE', 'amount': 150.0, 'target': 'job_102_escrow'},
        {'id': 'tx_89', 'type': 'IADE', 'amount': 50.0, 'target': 'user_2x1_wallet'},
        {'id': 'tx_90', 'type': 'ODEME', 'amount': 22.5, 'target': 'worker_991_wallet'},
      ]
    };
  }

  Future<bool> banWorker(String workerId) async {
    await Future.delayed(const Duration(seconds: 1));
    return true;
  }
}

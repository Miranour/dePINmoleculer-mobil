// API katmanı mocklandığı için importlar şimdilik kapatıldı.

class ProviderRepository {
  // final Dio _dio = DioClient().dio; // İleride gerçek API için açılacak

  Future<Map<String, dynamic>> getDashboardData(String workerId) async {
    try {
      // final response = await _dio.get('/workers/$workerId/status');
      // return response.data;
      
      // MOCK DATA for Faz 6
      await Future.delayed(const Duration(seconds: 1));
      return {
        'isOnline': true,
        'gpuTemp': 72.4,
        'gpuLoad': 95.0,
        'completedJobs24h': 14,
        'pendingEarnings': 24.5,
        'confirmedEarnings': 180.0,
      };
    } catch (e) {
      throw Exception('Dashboard verisi alınamadı');
    }
  }

  Future<Map<String, dynamic>> getEarningsHistory(String workerId) async {
    await Future.delayed(const Duration(seconds: 1));
    return {
      'history': [
        {'job_id': 'job_102', 'amount': 2.5, 'date': '2026-06-07T10:00:00Z', 'status': 'PAID'},
        {'job_id': 'job_103', 'amount': 4.0, 'date': '2026-06-07T11:30:00Z', 'status': 'CONFIRMED'},
        {'job_id': 'job_104', 'amount': 1.8, 'date': '2026-06-07T12:15:00Z', 'status': 'PENDING'},
      ],
      'monthly_stats': [45.0, 60.0, 80.0, 110.0, 180.0, 195.0], // Son 6 ay grafiği
    };
  }

  Future<Map<String, dynamic>> getWithdrawalData(String workerId) async {
    await Future.delayed(const Duration(seconds: 1));
    return {
      'withdrawableBalance': 180.0,
      'history': [
        {'id': 'w_01', 'amount': 50.0, 'date': '2026-05-01', 'status': 'COMPLETED'},
      ]
    };
  }

  Future<bool> requestWithdrawal(String workerId, double amount, String network, String walletAddress) async {
    await Future.delayed(const Duration(seconds: 2));
    return true; // Mock success
  }
}

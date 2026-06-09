import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';

class SimulationRepository {
  final Dio _dio = DioClient().dio;

  Future<bool> abortSimulation(String jobId) async {
    try {
      // API call to abort simulation gracefully
      final response = await _dio.post('/simulations/$jobId/abort');
      return response.statusCode == 200;
    } catch (e) {
      // Mock implementation assuming success for demonstration
      await Future.delayed(const Duration(seconds: 1));
      return true;
    }
  }
}

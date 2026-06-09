import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import '../bloc/simulation_bloc.dart';
import '../bloc/simulation_event.dart';
import '../bloc/simulation_state.dart';
import 'scientific_report_screen.dart';

class SimulationDashboardScreen extends StatelessWidget {
  const SimulationDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Canlı Simülasyon'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Arka planda simülasyon devam etse bile kullanıcı çizim ekranına dönebilir
            context.pop();
          },
        ),
      ),
      body: BlocConsumer<SimulationBloc, SimulationState>(
        listener: (context, state) {
          if (state is SimulationFailed) {
            if (state.errorCode == 'ERR_THERMAL_LIMIT' || state.errorCode == 'ERR_HARDWARE_FAULT') {
              // Soft sarı uyarı
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: Colors.amber[800],
                  content: const Text(
                    'Bağlı donanımda sıcaklık sınırı aşıldı. İşiniz ağ tarafından otomatik olarak yeni bir temiz düğüme aktarılıyor, lütfen bekleyin.',
                    style: TextStyle(color: Colors.white),
                  ),
                  duration: const Duration(seconds: 5),
                ),
              );
            } else if (state.errorCode == 'ERR_OUT_OF_VRAM') {
              // Kırmızı Modal ve Geri Fırlatma
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => AlertDialog(
                  backgroundColor: Colors.red[900],
                  title: const Text('VRAM Aşımı', style: TextStyle(color: Colors.white)),
                  content: const Text('Molekül boyutu atanan GPU sınırlarını aştı.', style: TextStyle(color: Colors.white)),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop(); // Close dialog
                        context.pop(); // Geri fırlat
                      },
                      child: const Text('Tamam', style: TextStyle(color: Colors.white)),
                    )
                  ],
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Hata: \${state.errorMessage}')),
              );
            }
          } else if (state is SimulationAborted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Simülasyon durduruldu, bakiye iade edildi.')),
            );
            context.pop();
          }
        },
        builder: (context, state) {
          if (state is SimulationInitial) {
            return const Center(child: Text('Simülasyon henüz başlamadı.'));
          }
          if (state is SimulationAborting) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.red),
                  SizedBox(height: 16),
                  Text('İptal ediliyor (Graceful Abort)...', style: TextStyle(color: Colors.red)),
                ],
              ),
            );
          }
          
          if (state is SimulationCompleted) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 80),
                  const SizedBox(height: 16),
                  Text('Simülasyon Bitti!', style: Theme.of(context).textTheme.headlineMedium),
                  Text('Job ID: \${state.jobId}'),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ScientificReportScreen(
                            jobId: state.jobId,
                          ),
                        ),
                      );
                    },
                    child: const Text('Bilimsel Raporu Gör'),
                  )
                ],
              ),
            );
          }

          if (state is SimulationValidating) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: Colors.blue),
                  const SizedBox(height: 24),
                  const Icon(Icons.security, size: 64, color: Colors.blueGrey),
                  const SizedBox(height: 16),
                  Text(
                    'SPOT-CHECKING AKTİF',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                ],
              ),
            );
          }

          if (state is SimulationRunning) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  // Circular Progress
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 150,
                        height: 150,
                        child: CircularProgressIndicator(
                          value: state.progress / 100,
                          strokeWidth: 12,
                          backgroundColor: Colors.grey[800],
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                      Text(
                        '\${state.progress.toInt()}%',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                      )
                    ],
                  ),
                  const SizedBox(height: 32),
                  const Text('Canlı Bağlanma Enerjisi (kcal/mol)', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  
                  // FL Chart - Enerji Tüneli
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: LineChart(
                        LineChartData(
                          gridData: FlGridData(show: true, drawVerticalLine: false),
                          titlesData: FlTitlesData(
                            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40)),
                            bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          ),
                          borderData: FlBorderData(show: false),
                          lineBarsData: [
                            LineChartBarData(
                              spots: state.energyHistory.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value)).toList(),
                              isCurved: true,
                              color: Theme.of(context).colorScheme.secondary,
                              barWidth: 3,
                              isStrokeCapRound: true,
                              dotData: FlDotData(show: false),
                              belowBarData: BarAreaData(
                                show: true,
                                color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.2),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  // Graceful Abort Butonu
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        context.read<SimulationBloc>().add(const AbortSimulation(jobId: 'current_job'));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[800],
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.cancel),
                      label: const Text('Graceful Abort (İptal ve İade)'),
                    ),
                  ),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/provider_bloc.dart';
import '../../bloc/provider_state.dart';

class ProviderDashboardView extends StatelessWidget {
  const ProviderDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProviderBloc, ProviderState>(
      buildWhen: (previous, current) => current is ProviderDashboardLoaded || current is ProviderLoading,
      builder: (context, state) {
        if (state is ProviderLoading) return const Center(child: CircularProgressIndicator());
        if (state is ProviderDashboardLoaded) {
          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              // Online Status & Worker Info
              Card(
                child: ListTile(
                  leading: Icon(
                    state.isOnline ? Icons.cloud_done : Icons.cloud_off,
                    color: state.isOnline ? Colors.green : Colors.red,
                    size: 40,
                  ),
                  title: const Text('Worker Durumu'),
                  subtitle: Text(state.isOnline ? 'Çevrimiçi ve Görev Bekliyor' : 'Çevrimdışı'),
                ),
              ),
              const SizedBox(height: 16),
              // GPU Metrics
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      title: 'GPU Yükü',
                      value: '\${state.gpuLoad}%',
                      icon: Icons.memory,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _MetricCard(
                      title: 'Sıcaklık',
                      value: '\${state.gpuTemp}°C',
                      icon: Icons.thermostat,
                      color: state.gpuTemp > 80 ? Colors.red : Colors.orange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Earnings Summary
              Card(
                color: Theme.of(context).primaryColor,
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      const Text('Toplam Onaylanmış Kazanç', style: TextStyle(color: Colors.white70)),
                      Text('\${state.confirmedEarnings} DPN', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            children: [
                              const Text('Bekleyen', style: TextStyle(color: Colors.white70)),
                              Text('\${state.pendingEarnings} DPN', style: const TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          Column(
                            children: [
                              const Text('24S Tamamlanan', style: TextStyle(color: Colors.white70)),
                              Text('\${state.completedJobs24h} İşlem', style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              )
            ],
          );
        }
        return const Center(child: Text('Veri yüklenemedi.'));
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricCard({required this.title, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(color: Colors.grey)),
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

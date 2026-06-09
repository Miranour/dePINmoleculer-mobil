import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/admin_bloc.dart';
import '../../bloc/admin_state.dart';

class AdminDashboardView extends StatelessWidget {
  const AdminDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdminBloc, AdminState>(
      buildWhen: (previous, current) => current is AdminDashboardLoaded || current is AdminLoading,
      builder: (context, state) {
        if (state is AdminLoading) return const Center(child: CircularProgressIndicator());
        if (state is AdminDashboardLoaded) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Küresel Ağ (Global Network)', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Card(
                  color: Colors.blueGrey[900],
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        const Text('Toplam Ağ Gücü', style: TextStyle(color: Colors.white70)),
                        Text('\${state.totalFlops} PetaFLOPS', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              const Icon(Icons.computer, size: 40, color: Colors.blue),
                              const SizedBox(height: 8),
                              const Text('Aktif Node'),
                              Text('\${state.activeNodes}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              Icon(Icons.thermostat, size: 40, color: state.avgTemperature > 80 ? Colors.red : Colors.orange),
                              const SizedBox(height: 8),
                              const Text('Ortalama Sıcaklık'),
                              Text('\${state.avgTemperature}°C', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }
        return const Center(child: Text('Veri yüklenemedi.'));
      },
    );
  }
}

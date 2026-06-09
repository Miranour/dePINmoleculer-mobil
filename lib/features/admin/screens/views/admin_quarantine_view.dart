import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/admin_bloc.dart';
import '../../bloc/admin_event.dart';
import '../../bloc/admin_state.dart';

class AdminQuarantineView extends StatelessWidget {
  const AdminQuarantineView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdminBloc, AdminState>(
      buildWhen: (previous, current) => current is AdminQuarantineLoaded || current is AdminLoading,
      builder: (context, state) {
        if (state is AdminLoading) return const Center(child: CircularProgressIndicator());
        if (state is AdminQuarantineLoaded) {
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: state.quarantinedWorkers.length,
            itemBuilder: (context, index) {
              final worker = state.quarantinedWorkers[index];
              return Card(
                color: worker['status'] == 'Kalıcı Ban (Blacklisted)' ? Colors.red[50] : null,
                child: ListTile(
                  leading: const Icon(Icons.warning, color: Colors.red),
                  title: Text(worker['worker_id'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Sebep: \${worker["reason"]}'),
                      Text('Durum: \${worker["status"]}'),
                    ],
                  ),
                  trailing: worker['status'] != 'Kalıcı Ban (Blacklisted)'
                      ? IconButton(
                          icon: const Icon(Icons.block, color: Colors.red),
                          tooltip: 'Ağdan Men Et (Ban)',
                          onPressed: () {
                            context.read<AdminBloc>().add(BanWorker(workerId: worker['worker_id']));
                          },
                        )
                      : const Icon(Icons.gavel, color: Colors.black),
                ),
              );
            },
          );
        }
        return const Center(child: Text('Veri bulunamadı.'));
      },
    );
  }
}

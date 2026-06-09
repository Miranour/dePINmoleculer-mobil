import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/admin_bloc.dart';
import '../../bloc/admin_state.dart';

class AdminLedgerView extends StatelessWidget {
  const AdminLedgerView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdminBloc, AdminState>(
      buildWhen: (previous, current) => current is AdminLedgerLoaded || current is AdminLoading,
      builder: (context, state) {
        if (state is AdminLoading) return const Center(child: CircularProgressIndicator());
        if (state is AdminLedgerLoaded) {
          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              Card(
                color: Colors.blue[50],
                child: ListTile(
                  leading: const Icon(Icons.queue, size: 40, color: Colors.blue),
                  title: const Text('Kuyruktaki Simülasyonlar (RabbitMQ)'),
                  trailing: Text('\${state.pendingSimulations}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 24),
              const Text('DePIN Finansal Ledger Hareketleri', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const Divider(),
              ...state.ledgerMovements.map((tx) {
                return ListTile(
                  leading: Icon(
                    tx['type'] == 'BLOKE' ? Icons.lock : (tx['type'] == 'IADE' ? Icons.refresh : Icons.payment),
                    color: tx['type'] == 'BLOKE' ? Colors.orange : (tx['type'] == 'IADE' ? Colors.blue : Colors.green),
                  ),
                  title: Text('\${tx["type"]} (\${tx["id"]})'),
                  subtitle: Text('Hedef: \${tx["target"]}'),
                  trailing: Text('\${tx["amount"]} DPN', style: const TextStyle(fontWeight: FontWeight.bold)),
                );
              }),
            ],
          );
        }
        return const Center(child: Text('Veri bulunamadı.'));
      },
    );
  }
}

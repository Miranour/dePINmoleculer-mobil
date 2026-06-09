import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/provider_bloc.dart';
import '../../bloc/provider_event.dart';
import '../../bloc/provider_state.dart';

class ProviderWithdrawalView extends StatefulWidget {
  const ProviderWithdrawalView({super.key});

  @override
  State<ProviderWithdrawalView> createState() => _ProviderWithdrawalViewState();
}

class _ProviderWithdrawalViewState extends State<ProviderWithdrawalView> {
  final TextEditingController _walletController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  String _selectedNetwork = 'Solana';

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProviderBloc, ProviderState>(
      listener: (context, state) {
        if (state is ProviderWithdrawalSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Çekim talebi başarıyla oluşturuldu.')));
          _amountController.clear();
        } else if (state is ProviderError) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      buildWhen: (previous, current) => current is ProviderWithdrawalLoaded || current is ProviderWithdrawalRequested,
      builder: (context, state) {
        if (state is ProviderWithdrawalRequested) {
          return const Center(child: CircularProgressIndicator());
        }
        
        if (state is ProviderWithdrawalLoaded) {
          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      const Text('Çekilebilir Bakiye'),
                      Text('\${state.withdrawableBalance} DPN', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.green)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text('Çekim Talebi Oluştur', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                // value: _selectedNetwork, // Dropped to avoid deprecated warning, use UI state correctly or update to Flutter 3.27+ standard
                items: ['Solana', 'Ethereum', 'Polygon'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (val) => setState(() => _selectedNetwork = val!),
                decoration: const InputDecoration(labelText: 'Kripto Ağ', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _walletController,
                decoration: const InputDecoration(labelText: 'Cüzdan Adresi', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Miktar (DPN)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  final amount = double.tryParse(_amountController.text) ?? 0.0;
                  if (amount > 0 && amount <= state.withdrawableBalance && _walletController.text.isNotEmpty) {
                    context.read<ProviderBloc>().add(RequestWithdrawal(
                      workerId: 'worker_991',
                      amount: amount,
                      network: _selectedNetwork,
                      walletAddress: _walletController.text,
                    ));
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Geçersiz miktar veya boş adres.')));
                  }
                },
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                child: const Text('Çekim Yap'),
              ),
              const Divider(height: 48),
              const Text('Geçmiş Çekimler', style: TextStyle(fontWeight: FontWeight.bold)),
              ...state.withdrawalHistory.map((item) {
                return ListTile(
                  leading: const Icon(Icons.history),
                  title: Text('\${item["amount"]} DPN'),
                  subtitle: Text(item['date']),
                  trailing: Text(item['status'], style: TextStyle(color: item['status'] == 'COMPLETED' ? Colors.green : Colors.orange)),
                );
              }),
            ],
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

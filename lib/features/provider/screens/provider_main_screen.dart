import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/provider_bloc.dart';
import '../bloc/provider_event.dart';
import 'provider_settings_screen.dart';
import 'views/provider_dashboard_view.dart';
import 'views/provider_earnings_view.dart';
import 'views/provider_withdrawal_view.dart';

class ProviderMainScreen extends StatefulWidget {
  const ProviderMainScreen({super.key});

  @override
  State<ProviderMainScreen> createState() => _ProviderMainScreenState();
}

class _ProviderMainScreenState extends State<ProviderMainScreen> {
  int _currentIndex = 0;
  final String _mockWorkerId = 'worker_991';

  @override
  void initState() {
    super.initState();
    _fetchDataForIndex(_currentIndex);
  }

  void _fetchDataForIndex(int index) {
    final bloc = context.read<ProviderBloc>();
    if (index == 0) {
      bloc.add(FetchDashboardData(workerId: _mockWorkerId));
    } else if (index == 1) {
      bloc.add(FetchEarningsHistory(workerId: _mockWorkerId));
    } else if (index == 2) {
      bloc.add(FetchWithdrawalData(workerId: _mockWorkerId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GPU Provider Paneli'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProviderSettingsScreen()),
              );
            },
          )
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          ProviderDashboardView(),
          ProviderEarningsView(),
          ProviderWithdrawalView(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
          _fetchDataForIndex(index);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Panel'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Kazançlar'),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: 'Çekim'),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/admin_bloc.dart';
import '../bloc/admin_event.dart';
import 'views/admin_dashboard_view.dart';
import 'views/admin_quarantine_view.dart';
import 'views/admin_ledger_view.dart';

class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _fetchDataForIndex(_currentIndex);
  }

  void _fetchDataForIndex(int index) {
    final bloc = context.read<AdminBloc>();
    if (index == 0) {
      bloc.add(FetchAdminDashboard());
    } else if (index == 1) {
      bloc.add(FetchQuarantineList());
    } else if (index == 2) {
      bloc.add(FetchLedgerData());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sistem Yöneticisi Paneli'),
        backgroundColor: Colors.red[900], // Admin color theme
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          AdminDashboardView(),
          AdminQuarantineView(),
          AdminLedgerView(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.red[900],
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
          _fetchDataForIndex(index);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.public), label: 'Ağ Durumu'),
          BottomNavigationBarItem(icon: Icon(Icons.warning), label: 'Karantina'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Ledger'),
        ],
      ),
    );
  }
}

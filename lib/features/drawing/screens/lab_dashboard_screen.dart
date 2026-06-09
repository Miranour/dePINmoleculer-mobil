import 'package:flutter/material.dart';
import '../widgets/drawing_canvas.dart';
import '../widgets/molecule_3d_viewer.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../simulation/bloc/simulation_bloc.dart';
import '../../simulation/bloc/simulation_event.dart';
import '../../simulation/screens/simulation_dashboard_screen.dart';
import '../../wallet/screens/wallet_screen.dart';

class LabDashboardScreen extends StatefulWidget {
  const LabDashboardScreen({super.key});

  @override
  State<LabDashboardScreen> createState() => _LabDashboardScreenState();
}

class _LabDashboardScreenState extends State<LabDashboardScreen> {
  int _currentIndex = 0;
  String _currentSmiles = 'CC(=O)OC1=CC=CC=C1C(=O)O'; // Aspirin as default
  final GlobalKey<DrawingCanvasWidgetState> _canvasKey = GlobalKey<DrawingCanvasWidgetState>();

  void _onSmilesGenerated(String smiles) {
    setState(() {
      _currentSmiles = smiles;
    });
  }

  bool _validateMolecule() {
    final state = _canvasKey.currentState;
    if (state == null) return true;
    
    final atoms = state.currentAtoms;
    final bonds = state.currentBonds;
    
    if (atoms.isEmpty) {
      _showError('Çizim alanı boş. Lütfen bir molekül çizin.');
      return false;
    }

    Map<int, int> valencyCount = {};
    for (var bond in bonds) {
      valencyCount[bond.startIndex] = (valencyCount[bond.startIndex] ?? 0) + bond.type;
      valencyCount[bond.endIndex] = (valencyCount[bond.endIndex] ?? 0) + bond.type;
    }

    Map<String, int> maxValencyRules = {
      'C': 4,
      'O': 2,
      'N': 4, // Azot 3 veya 4 (amonyum) olabilir
      'S': 6,
      'H': 1,
    };

    for (int i = 0; i < atoms.length; i++) {
      String symbol = atoms[i].symbol;
      int count = valencyCount[i] ?? 0;
      
      if (maxValencyRules.containsKey(symbol)) {
        int maxValency = maxValencyRules[symbol]!;
        if (count > maxValency) {
          _showError('$symbol atomu en fazla $maxValency bağ yapabilir (Çizimde $count bağ var). Lütfen çizimi düzeltin.');
          return false;
        }
      }
    }
    
    return true;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mobile Lab'),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_balance_wallet),
            tooltip: 'DePIN Cüzdanı',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WalletScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.play_arrow),
            tooltip: 'Simülasyonu Başlat',
            onPressed: () {
              if (!_validateMolecule()) return;
              
              context.read<SimulationBloc>().add(StartSimulation(smiles: _currentSmiles));
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (_) => const SimulationDashboardScreen())
              );
            },
          )
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          DrawingCanvasWidget(key: _canvasKey, onSmilesGenerated: _onSmilesGenerated),
          Molecule3DViewer(smiles: _currentSmiles),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.draw),
            label: '2D Çizim',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.view_in_ar),
            label: '3D Önizleme',
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../bloc/provider_bloc.dart';
import '../../bloc/provider_state.dart';

class ProviderEarningsView extends StatelessWidget {
  const ProviderEarningsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProviderBloc, ProviderState>(
      buildWhen: (previous, current) => current is ProviderEarningsLoaded || current is ProviderLoading,
      builder: (context, state) {
        if (state is ProviderLoading) return const Center(child: CircularProgressIndicator());
        if (state is ProviderEarningsLoaded) {
          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('Son 6 Aylık Kazanç Grafiği', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              Container(
                height: 200,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: 200,
                    barTouchData: BarTouchData(enabled: false),
                    titlesData: FlTitlesData(
                      show: true,
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: true, getTitlesWidget: (value, meta) {
                          const style = TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 14);
                          switch (value.toInt()) {
                            case 0: return const Text('Oca', style: style);
                            case 1: return const Text('Şub', style: style);
                            case 2: return const Text('Mar', style: style);
                            case 3: return const Text('Nis', style: style);
                            case 4: return const Text('May', style: style);
                            case 5: return const Text('Haz', style: style);
                            default: return const Text('');
                          }
                        }),
                      ),
                      leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    gridData: FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    barGroups: state.monthlyStats.asMap().entries.map((e) {
                      return BarChartGroupData(
                        x: e.key,
                        barRods: [
                          BarChartRodData(
                            toY: e.value,
                            color: Theme.of(context).primaryColor,
                            width: 16,
                            borderRadius: const BorderRadius.only(topLeft: Radius.circular(4), topRight: Radius.circular(4)),
                          )
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
              const Divider(height: 32),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Align(alignment: Alignment.centerLeft, child: Text('Son İşlemler', style: TextStyle(fontWeight: FontWeight.bold))),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: state.earningsHistory.length,
                  itemBuilder: (context, index) {
                    final item = state.earningsHistory[index];
                    final bool isPending = item['status'] == 'PENDING';
                    return ListTile(
                      leading: Icon(
                        isPending ? Icons.pending_actions : Icons.check_circle,
                        color: isPending ? Colors.orange : Colors.green,
                      ),
                      title: Text(item['job_id']),
                      subtitle: Text(item['date']),
                      trailing: Text('+\${item["amount"]} DPN', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    );
                  },
                ),
              )
            ],
          );
        }
        return const Center(child: Text('Hata oluştu.'));
      },
    );
  }
}

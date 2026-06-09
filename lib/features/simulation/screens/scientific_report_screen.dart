import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class ScientificReportScreen extends StatelessWidget {
  final String jobId;
  final String smiles;

  const ScientificReportScreen({
    super.key,
    required this.jobId,
    this.smiles = 'CC(=O)OC1=CC=CC=C1C(=O)O', // Aspirin mock
  });

  Future<void> _generatePdf() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(level: 0, child: pw.Text('DePIN Mobile Lab - Bilimsel Rapor')),
              pw.SizedBox(height: 20),
              pw.Text('Job ID: $jobId', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text('Molekül SMILES: $smiles'),
              pw.Text('Tarih: \${DateTime.now().toLocal()}'),
              pw.SizedBox(height: 40),
              pw.Text('Simülasyon Özeti', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.Text('DePIN ağında bağlanan düğüm sayısı: 14'),
              pw.Text('Spot-checking doğruluk oranı: %100'),
              pw.Text('Ortalama Bağlanma Enerjisi: -8.4 kcal/mol'),
              pw.SizedBox(height: 40),
              pw.Text('ADMET Risk Analizi (Mock)', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.Text('Emilim (Absorption): Yüksek'),
              pw.Text('Dağılım (Distribution): Orta'),
              pw.Text('Metabolizma (Metabolism): Stabil'),
              pw.Text('Boşaltım (Excretion): Hızlı'),
              pw.Text('Toksisite (Toxicity): Düşük'),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'DePIN_Report_$jobId.pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Simülasyon Karnesi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: 'PDF İndir',
            onPressed: _generatePdf,
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Özet Rapor', style: Theme.of(context).textTheme.titleLarge),
                    const Divider(),
                    Text('Job ID: $jobId', style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('Bağlanma Enerjisi: -8.4 kcal/mol', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                    const Text('Spot-Check Durumu: BAŞARILI', style: TextStyle(color: Colors.blue)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Text('ADMET Risk Skorları', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: RadarChart(
                RadarChartData(
                  radarShape: RadarShape.polygon,
                  tickCount: 3,
                  ticksTextStyle: const TextStyle(color: Colors.transparent),
                  titlePositionPercentageOffset: 0.1,
                  getTitle: (index, angle) {
                    const titles = ['Emilim', 'Dağılım', 'Metabolizma', 'Boşaltım', 'Toksisite'];
                    return RadarChartTitle(
                      text: titles[index],
                      angle: 0, // Metinler düz dursun
                    );
                  },
                  dataSets: [
                    RadarDataSet(
                      fillColor: Theme.of(context).primaryColor.withValues(alpha: 0.4),
                      borderColor: Theme.of(context).primaryColor,
                      entryRadius: 4,
                      dataEntries: const [
                        RadarEntry(value: 4), // Emilim (0-5)
                        RadarEntry(value: 3), // Dağılım
                        RadarEntry(value: 5), // Metabolizma
                        RadarEntry(value: 4), // Boşaltım
                        RadarEntry(value: 1), // Toksisite (Düşük olması iyi)
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _generatePdf,
              icon: const Icon(Icons.download),
              label: const Text('Bilimsel Raporu Cihaza İndir (PDF)'),
            ),
          ],
        ),
      ),
    );
  }
}

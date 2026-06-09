import 'package:flutter/material.dart';

class ProviderSettingsScreen extends StatefulWidget {
  const ProviderSettingsScreen({super.key});

  @override
  State<ProviderSettingsScreen> createState() => _ProviderSettingsScreenState();
}

class _ProviderSettingsScreenState extends State<ProviderSettingsScreen> {
  final _walletController = TextEditingController(text: 'sol_address_92x...');
  bool _autoWithdraw = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Uzaktan Ayarlar')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Text('Ödeme Ayarları', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 16),
          TextField(
            controller: _walletController,
            decoration: const InputDecoration(
              labelText: 'Varsayılan Cüzdan Adresi (Solana)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            title: const Text('Otomatik Çekim (Her Cuma)'),
            subtitle: const Text('Bakiyeniz 100 DPN\'yi geçtiğinde otomatik cüzdana aktarılır.'),
            value: _autoWithdraw,
            onChanged: (val) => setState(() => _autoWithdraw = val),
          ),
          const Divider(height: 48),
          const Text('Donanım Sınırları (Sadece Okunur)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 16),
          const ListTile(
            leading: Icon(Icons.security, color: Colors.blue),
            title: Text('Güvenlik Kilidi Aktif'),
            subtitle: Text('Donanım hız aşırtma (Overclock) ve güç limiti ayarları sadece fiziksel PC üzerinden değiştirilebilir. Mobil uygulamadan müdahale kapalıdır.'),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ayarlar başarıyla kaydedildi.')));
            },
            child: const Text('Ayarları Kaydet'),
          )
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  bool _isAvailable = false;

  @override
  void initState() {
    super.initState();
    _initStoreInfo();
  }

  Future<void> _initStoreInfo() async {
    final bool isAvailable = await _inAppPurchase.isAvailable();
    setState(() {
      _isAvailable = isAvailable;
    });
  }

  void _buyCredits() async {
    if (!_isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mağaza bağlantısı kurulamadı. (Geliştirici Modu aktif olmayabilir)')),
      );
      return;
    }
    
    // In-App Purchase mock flow
    const Set<String> kIds = <String>{'credit_pack_100'};
    final ProductDetailsResponse response = await _inAppPurchase.queryProductDetails(kIds);
    if (!mounted) return;
    
    if (response.productDetails.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ürün bulunamadı (Play Console yapılandırması gerekli).')),
      );
      return;
    }
    
    final ProductDetails productDetails = response.productDetails.first;
    final PurchaseParam purchaseParam = PurchaseParam(productDetails: productDetails);
    _inAppPurchase.buyConsumable(purchaseParam: purchaseParam);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Araştırmacı Cüzdanı'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          // Bakiye Kartı
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2C3E50), Color(0xFF1ABC9C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              children: [
                Text('Mevcut Bakiye', style: TextStyle(color: Colors.white70, fontSize: 16)),
                SizedBox(height: 8),
                Text('1,450 DPN', style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold)),
                SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Bloke Edilen (Aktif İş)', style: TextStyle(color: Colors.white70)),
                        Text('150 DPN', style: TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold, fontSize: 18)),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('Toplam Harcanan', style: TextStyle(color: Colors.white70)),
                        Text('3,200 DPN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                      ],
                    )
                  ],
                )
              ],
            ),
          ),
          const SizedBox(height: 32),
          Text('Bakiye Yükle (In-App Purchase)', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          ListTile(
            tileColor: Theme.of(context).cardColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            leading: const Icon(Icons.monetization_on, color: Colors.green, size: 40),
            title: const Text('1000 DPN Kredisi'),
            subtitle: const Text('\$9.99'),
            trailing: ElevatedButton(
              onPressed: _buyCredits,
              child: const Text('Satın Al'),
            ),
          ),
          const SizedBox(height: 12),
          ListTile(
            tileColor: Theme.of(context).cardColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            leading: const Icon(Icons.monetization_on, color: Colors.blue, size: 40),
            title: const Text('5000 DPN Kredisi (Avantajlı)'),
            subtitle: const Text('\$39.99'),
            trailing: ElevatedButton(
              onPressed: _buyCredits,
              child: const Text('Satın Al'),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart' as xml;
import 'dart:async';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: CurrencyStatusPage(),
      debugShowCheckedModeBanner: false,
    );  
  }
}

class CurrencyStatusPage extends StatefulWidget {
  const CurrencyStatusPage({super.key});
  @override
  State<CurrencyStatusPage> createState() => _CurrencyStatusPageState();
}

class _CurrencyStatusPageState extends State<CurrencyStatusPage> {
  Map<String, String> _rates = {};
  String _date = '';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _fetchRates();
    // Her 1 dakikada bir kurları yenile
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => _fetchRates());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _fetchRates() async {
    try {
      final response =
          await http.get(Uri.parse('https://www.tcmb.gov.tr/kurlar/today.xml'));
      if (response.statusCode == 200) {
        final document = xml.XmlDocument.parse(response.body);
        final date = document.rootElement.getAttribute('Tarih');
        final Map<String, String> rates = {};

        for (var currency in document.findAllElements('Currency')) {
          final code = currency.getAttribute('CurrencyCode');
          final buying = currency.getElement('ForexBuying')?.text;
          if (code != null && buying != null) {
            rates[code] = buying;
          }
        }

        setState(() {
          _rates = rates;
          _date = date ?? '';
        });
      }
    } catch (e) {
      // Hata durumunda boş bırak
      setState(() {
        _rates = {};
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kurlar')),
      body: Stack(
        children: [
          const Center(
              child: Text('Murat Bolulu', style: TextStyle(fontSize: 24))),

          // Sağ üst köşede scrollable kurlar
          Positioned(
            top: 20,
            right: 20,
            child: Container(
              width: 150, // Kutu genişliği
              height: 250, // Kutu yüksekliği, scroll için sınırlı
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white70,
                borderRadius: BorderRadius.circular(8),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: Offset(2, 2),
                  ),
                ],
              ),
              child: _rates.isEmpty
                  ? const CircularProgressIndicator()
                  : SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Tarih: $_date', style: const TextStyle(fontSize: 12)),
                          const SizedBox(height: 5),
                          ..._rates.entries
                              .map((e) => Text('${e.key}: ${e.value}',
                                  style: const TextStyle(fontSize: 14))),
                        ],
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

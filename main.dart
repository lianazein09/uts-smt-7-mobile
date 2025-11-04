import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Deteksi Kanker Serviks',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const InputScreen(),
    );
  }
}

class InputScreen extends StatefulWidget {
  const InputScreen({super.key});

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  final TextEditingController hbController = TextEditingController();
  final TextEditingController leukositController = TextEditingController();
  final TextEditingController trombositController = TextEditingController();

  bool isLoading = false;

Future<void> kirimData() async {
  final hb = hbController.text.trim();
  final leukosit = leukositController.text.trim();
  final trombosit = trombositController.text.trim();

  if (hb.isEmpty || leukosit.isEmpty || trombosit.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Semua kolom harus diisi")),
    );
    return;
  }

  setState(() => isLoading = true);

  try {
    // Untuk Flutter Web di laptop pakai 127.0.0.1
    final url = Uri.parse('http://127.0.0.1:5000/predict');


    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'hb': hb,
        'leukosit': leukosit,
        'trombosit': trombosit,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultScreen(result: data),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Gagal menghubungi server Flask")),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Terjadi kesalahan: $e")),
    );
  } finally {
    setState(() => isLoading = false);
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 200, 240, 255),
      appBar: AppBar(
        title: const Text('Deteksi Kanker Serviks'),
        backgroundColor: Colors.blue,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: hbController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Hb (g/dL)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: leukositController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Leukosit (/µL)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: trombositController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Trombosit (/µL)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 14),
              ),
              onPressed: isLoading ? null : kirimData,
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      "Prediksi",
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class ResultScreen extends StatelessWidget {
  final Map<String, dynamic> result;

  const ResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final label = result['label'] ?? "Tidak diketahui";
    final prob = result['prob'] ?? 0.0;
    final percent = (prob * 100).toStringAsFixed(2);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hasil Prediksi'),
        backgroundColor: Colors.blue,
      ),
      body: Center(
        child: Card(
          elevation: 8,
          margin: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Hasil Prediksi:",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey[800]),
                ),
                const SizedBox(height: 16),
                Text(
                  label == "KANKER" ? "🩸 KANKER TERDETEKSI" : "✅ TIDAK KANKER",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: label == "KANKER" ? Colors.red : Colors.green,
                  ),
                ),
                const SizedBox(height: 16),
                Text("Probabilitas: $percent%"),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Kembali"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'weather_service.dart';
import 'history_screen.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: WeatherScreen(),
  ));
}

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});
  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final cityController = TextEditingController();
  Map<String, dynamic>? weather;
  bool loading = false;
  bool saving = false;
  bool saved = false;
  String error = '';

  Future<void> searchWeather() async {
    final city = cityController.text.trim();
    if (city.isEmpty || loading || saving) return;
    setState(() { loading = true; error = ''; weather = null; saved = false; });
    try {
      final result = await WeatherService.fetchWeather(city);
      if (mounted) setState(() { weather = result; });
    } catch (e) {
      if (mounted) setState(() { error = 'Could not load weather. $e'; });
    } finally {
      if (mounted) setState(() { loading = false; });
    }
  }

  Future<void> saveWeather() async {
    if (weather == null || saving || saved) return;
    setState(() { saving = true; });
    try {
      await DatabaseHelper.insertWeather(weather!);
      if (!mounted) return;
      setState(() { saved = true; });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Weather saved!')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Save failed: $e')));
    } finally {
      if (mounted) setState(() { saving = false; });
    }
  }

  @override
  void dispose() {
    cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      appBar: AppBar(title: const Text('Weather App'), backgroundColor: Colors.blue.shade200),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: cityController,
            onSubmitted: (_) => searchWeather(),
            decoration: InputDecoration(
              labelText: 'Enter city name', border: const OutlineInputBorder(),
              suffixIcon: IconButton(icon: const Icon(Icons.search), onPressed: loading || saving ? null : searchWeather),
            ),
          ),
          const SizedBox(height: 20),
          if (loading) const Center(child: CircularProgressIndicator()),
          if (error.isNotEmpty) Text(error, style: const TextStyle(color: Colors.red)),
          if (weather != null) ...[
            Card(child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(children: [
                Text('${weather!['city']}', style: const TextStyle(fontSize: 23)),
                Icon(weather!['condition'] == 'Clear sky' ? Icons.wb_sunny : Icons.cloud, size: 80, color: Colors.blue),
                Text('${weather!['temperature']} °C', style: const TextStyle(fontSize: 42)),
                Text('${weather!['condition']}', style: const TextStyle(fontSize: 20)),
                const SizedBox(height: 16),
                Text('Humidity: ${weather!['humidity']}%'),
                Text('Wind: ${weather!['wind']} km/h'),
                Text('Local time: ${weather!['date']}'),
              ]),
            )),
            ElevatedButton(onPressed: saving || saved ? null : saveWeather, child: Text(saved ? 'Saved' : 'Save Weather')),
          ],
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
            icon: const Icon(Icons.history), label: const Text('Weather History'),
          ),
          const Center(child: Text('Weather data: Open-Meteo')),
        ],
      ),
    );
  }
}

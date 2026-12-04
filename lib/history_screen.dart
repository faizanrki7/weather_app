import 'package:flutter/material.dart';
import 'database_helper.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<Map<String, dynamic>>> records;

  @override
  void initState() {
    super.initState();
    records = DatabaseHelper.getWeather();
  }

  void refresh() {
    if (mounted) setState(() { records = DatabaseHelper.getWeather(); });
  }

  Future<void> deleteRecord(int id) async {
    try {
      await DatabaseHelper.deleteWeather(id);
      refresh();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> editRecord(Map<String, dynamic> item) async {
    String city = item['city'];
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit saved city label'),
        content: TextFormField(initialValue: city, onChanged: (value) => city = value),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, city.trim()), child: const Text('Save')),
        ],
      ),
    );
    if (result == null || result.isEmpty) return;
    try {
      await DatabaseHelper.updateCity(item['id'], result);
      refresh();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Weather History')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: records,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          final items = snapshot.data ?? [];
          if (items.isEmpty) return const Center(child: Text('No saved weather records.'));
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return Card(child: ListTile(
                title: Text('${item['city']} - ${item['temperature']} °C'),
                subtitle: Text('${item['condition']}\nHumidity: ${item['humidity']}% | Wind: ${item['wind']} km/h\n${item['date']}'),
                isThreeLine: true,
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(icon: const Icon(Icons.edit), onPressed: () => editRecord(item)),
                  IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => deleteRecord(item['id'])),
                ]),
              ));
            },
          );
        },
      ),
    );
  }
}

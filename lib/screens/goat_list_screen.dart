import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/goat.dart';
import 'add_goat_screen.dart';

class GoatListScreen extends StatefulWidget {
  const GoatListScreen({super.key});

  @override
  State<GoatListScreen> createState() => _GoatListScreenState();
}

class _GoatListScreenState extends State<GoatListScreen> {
  List<Goat> _goats = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGoats();
  }

  Future<void> _loadGoats() async {
    final goats = await DatabaseHelper.instance.getAllGoats();
    setState(() {
      _goats = goats;
      _isLoading = false;
    });
  }

  Future<void> _deleteGoat(Goat goat) async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Goat'),
        content: Text('Delete ${goat.name} (${goat.tagNumber})?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await DatabaseHelper.instance.deleteGoat(goat.id!);
              Navigator.pop(ctx);
              _loadGoats();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Goats'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _goats.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.pets, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No goats yet', style: TextStyle(fontSize: 18)),
                      Text('Tap + to add your first goat'),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _goats.length,
                  itemBuilder: (context, index) {
                    final goat = _goats[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: goat.gender == 'Male' 
                              ? Colors.blue 
                              : Colors.pink,
                          child: Text(goat.name[0].toUpperCase()),
                        ),
                        title: Text('${goat.name} (${goat.tagNumber})'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Weight: ${goat.weight} kg'),
                            Text('Age: ${goat.ageInMonths} months'),
                            if (goat.readyForSlaughter)
                              const Chip(
                                label: Text('READY', style: TextStyle(fontSize: 10)),
                                backgroundColor: Colors.green,
                              ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteGoat(goat),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddGoatScreen(goat: goat),
                            ),
                          ).then((_) => _loadGoats());
                        },
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddGoatScreen()),
          ).then((_) => _loadGoats());
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
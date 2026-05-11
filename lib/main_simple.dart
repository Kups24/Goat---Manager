import 'package:flutter/material.dart';

void main() {
  runApp(const SimpleGoatApp());
}

class SimpleGoatApp extends StatelessWidget {
  const SimpleGoatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Goat Manager',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const SimpleHomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class SimpleHomeScreen extends StatefulWidget {
  const SimpleHomeScreen({super.key});

  @override
  State<SimpleHomeScreen> createState() => _SimpleHomeScreenState();
}

class _SimpleHomeScreenState extends State<SimpleHomeScreen> {
  final List<Map<String, dynamic>> _goats = [];
  final _formKey = GlobalKey<FormState>();
  
  final _tagController = TextEditingController();
  final _nameController = TextEditingController();
  final _weightController = TextEditingController();
  String _gender = 'Female';
  
  void _addGoat() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _goats.add({
          'tag': _tagController.text,
          'name': _nameController.text,
          'gender': _gender,
          'weight': double.parse(_weightController.text),
          'addedDate': DateTime.now(),
        });
      });
      _tagController.clear();
      _nameController.clear();
      _weightController.clear();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Goat added!')),
      );
      Navigator.pop(context);
    }
  }
  
  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Goat'),
        content: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _tagController,
                decoration: const InputDecoration(labelText: 'Tag Number'),
                validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField(
                value: _gender,
                items: const [
                  DropdownMenuItem(value: 'Female', child: Text('Female')),
                  DropdownMenuItem(value: 'Male', child: Text('Male')),
                ],
                onChanged: (v) => setState(() => _gender = v!),
                decoration: const InputDecoration(labelText: 'Gender'),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _weightController,
                decoration: const InputDecoration(labelText: 'Weight (kg)'),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v?.isEmpty ?? true) return 'Required';
                  if (double.tryParse(v!) == null) return 'Enter number';
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _addGoat,
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    int readyCount = _goats.where((g) => g['weight'] >= 25).length;
    double totalFeed = 0;
    for (var goat in _goats) {
      totalFeed += (goat['weight'] as double) * 0.03;
    }
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Goat Manager'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Stats cards
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Icon(Icons.pets, size: 32),
                          const SizedBox(height: 8),
                          Text(
                            '${_goats.length}',
                            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                          ),
                          const Text('Total Goats'),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Card(
                    color: readyCount > 0 ? Colors.green[50] : null,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Icon(Icons.kitchen, size: 32),
                          const SizedBox(height: 8),
                          Text(
                            '$readyCount',
                            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                          ),
                          const Text('Ready for Slaughter'),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Feed card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              color: Colors.orange[50],
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Daily Feed Needed', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text('3% of body weight', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                    Text(
                      '${totalFeed.toStringAsFixed(1)} kg',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.orange),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Goat list header
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('My Goats', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Goat list
          Expanded(
            child: _goats.isEmpty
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
                    itemBuilder: (ctx, index) {
                      final goat = _goats[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: goat['gender'] == 'Male' ? Colors.blue : Colors.pink,
                            child: Text(goat['name'][0].toUpperCase()),
                          ),
                          title: Text('${goat['name']} (${goat['tag']})'),
                          subtitle: Text('${goat['weight']} kg'),
                          trailing: goat['weight'] >= 25
                              ? const Chip(label: Text('READY'), backgroundColor: Colors.green)
                              : null,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
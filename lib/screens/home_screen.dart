import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:math';
import '../models/goat_model.dart';
import '../services/database_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseService _dbService = DatabaseService();
  late Box<GoatModel> _goatsBox;
  bool _isLoading = true;
  
  @override
  void initState() {
    super.initState();
    _init();
  }
  
  Future<void> _init() async {
    await _dbService.initHive();
    _goatsBox = Hive.box<GoatModel>(DatabaseService.goatsBox);
    setState(() {
      _isLoading = false;
    });
  }
  
  String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString() + 
           Random().nextInt(10000).toString();
  }
  
  Future<void> _addGoat(GoatModel goat) async {
    await _dbService.addLocalGoat(goat);
    setState(() {});
  }
  
  Future<void> _updateGoat(GoatModel goat) async {
    await _dbService.updateLocalGoat(goat);
    setState(() {});
  }
  
  Future<void> _deleteGoat(String id) async {
    await _dbService.deleteLocalGoat(id);
    setState(() {});
  }
  
  Future<void> _syncToCloud() async {
    await _dbService.syncAllToFirebase();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✅ Synced to cloud! Data backed up.')),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Goat Manager'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.cloud_upload),
            onPressed: _syncToCloud,
            tooltip: 'Sync to Cloud',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {}),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: _goatsBox.listenable(),
        builder: (context, Box<GoatModel> box, _) {
          final goats = box.values.toList();
          
          if (goats.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.pets, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No goats yet', style: TextStyle(fontSize: 18)),
                  Text('Tap + to add your first goat'),
                  SizedBox(height: 8),
                  Text('Data is saved locally and backed up to cloud!', 
                       style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            );
          }
          
          // Calculate statistics
          int readyCount = goats.where((g) => 
            DateTime.now().difference(g.birthDate).inDays >= 180 && g.weight >= 25).length;
          int pregnantCount = goats.where((g) => 
            g.gender == 'Female' && g.matingDate != null).length;
          double totalFeed = goats.fold(0, (sum, g) => sum + (g.weight * 0.03));
          int dewormingOverdue = goats.where((g) {
            if (g.lastDeworming == null) return false;
            int daysLeft = DateTime.now().difference(g.lastDeworming!.add(const Duration(days: 30))).inDays;
            return daysLeft >= 0;
          }).length;
          
          bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
          
          return Column(
            children: [
              // Stats Row 1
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
                              Text('${goats.length}', 
                                   style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                              const Text('Total Goats'),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Card(
                        color: readyCount > 0 ? (isDarkMode ? Colors.green[900] : Colors.green[50]) : null,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              const Icon(Icons.kitchen, size: 32),
                              const SizedBox(height: 8),
                              Text('$readyCount', 
                                   style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                              const Text('Ready'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Stats Row 2
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Card(
                        color: isDarkMode ? Colors.orange[900] : Colors.orange[50],
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              const Icon(Icons.feed, size: 32),
                              const SizedBox(height: 8),
                              Text('${totalFeed.toStringAsFixed(1)} kg',
                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, 
                                      color: isDarkMode ? Colors.orange[200] : Colors.orange)),
                              const Text('Daily Feed', style: TextStyle(fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Card(
                        color: pregnantCount > 0 ? (isDarkMode ? Colors.pink[900] : Colors.pink[50]) : null,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              const Icon(Icons.pregnant_woman, size: 32),
                              const SizedBox(height: 8),
                              Text('$pregnantCount',
                                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold,
                                      color: isDarkMode ? Colors.pink[200] : Colors.pink)),
                              const Text('Pregnant', style: TextStyle(fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Alert Bar
              Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: dewormingOverdue > 0
                          ? [Colors.red[700]!, Colors.red[800]!]
                          : [Colors.green[700]!, Colors.green[800]!],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(dewormingOverdue > 0 ? Icons.warning_amber_rounded : Icons.check_circle_rounded,
                            color: Colors.white, size: 28),
                        const SizedBox(width: 12),
                        Text(
                          dewormingOverdue > 0
                              ? '$dewormingOverdue GOAT(S) NEED DEWORMING!'
                              : 'ALL DEWORMING UP TO DATE',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              
              // Goats List Header
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('My Goats', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('Tap to expand', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              
              // Goats List
              Expanded(
                child: ListView.builder(
                  itemCount: goats.length,
                  itemBuilder: (ctx, index) {
                    final goat = goats[index];
                    int ageMonths = DateTime.now().difference(goat.birthDate).inDays ~/ 30;
                    bool ready = DateTime.now().difference(goat.birthDate).inDays >= 180 && goat.weight >= 25;
                    
                    String pregnancyStatus = _getPregnancyStatus(goat.matingDate);
                    String dewormingStatus = _getDewormingStatus(goat.lastDeworming);
                    Color dewormingColor = _getDewormingColor(goat.lastDeworming);
                    
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ExpansionTile(
                        leading: CircleAvatar(
                          backgroundColor: goat.gender == 'Male' ? Colors.blue : Colors.pink,
                          child: Text(goat.name[0].toUpperCase()),
                        ),
                        title: Text('${goat.name} (${goat.tag})'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('⚖️ ${goat.weight} kg  |  📅 $ageMonths months'),
                            if (goat.gender == 'Female' && goat.matingDate != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text('🤰 $pregnancyStatus',
                                    style: TextStyle(fontSize: 12,
                                        color: isDarkMode ? Colors.pink[300] : Colors.pink[700])),
                              ),
                            Row(
                              children: [
                                Icon(Icons.medication, size: 14, color: dewormingColor),
                                const SizedBox(width: 4),
                                Text(dewormingStatus,
                                    style: TextStyle(fontSize: 12, color: dewormingColor, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (ready)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(12)),
                                child: const Text('READY', style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
                              ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteGoat(goat.id),
                            ),
                          ],
                        ),
                        children: [
                          _buildDetailsPanel(goat, pregnancyStatus, dewormingStatus, dewormingColor),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
  
  Widget _buildDetailsPanel(GoatModel goat, String pregnancyStatus, String dewormingStatus, Color dewormingColor) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    int ageMonths = DateTime.now().difference(goat.birthDate).inDays ~/ 30;
    int ageDays = DateTime.now().difference(goat.birthDate).inDays;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey[900] : Colors.grey[50],
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(12),
          bottomRight: Radius.circular(12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('📋 BASIC INFORMATION', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 8),
          Text('• Tag Number: ${goat.tag}'),
          Text('• Name: ${goat.name}'),
          Text('• Gender: ${goat.gender}'),
          Text('• Birth Date: ${goat.birthDate.year}-${goat.birthDate.month}-${goat.birthDate.day}'),
          Text('• Age: $ageMonths months ($ageDays days)'),
          Text('• Weight: ${goat.weight} kg'),
          Text('• Daily Feed: ${(goat.weight * 0.03).toStringAsFixed(2)} kg'),
          
          if (goat.gender == 'Female') ...[
            const SizedBox(height: 12),
            const Divider(),
            const Text('🤰 BREEDING INFORMATION', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 8),
            if (goat.matingDate != null) ...[
              Text('• Mating Date: ${goat.matingDate!.year}-${goat.matingDate!.month}-${goat.matingDate!.day}'),
              Text('• Expected Kidding: ${goat.matingDate!.add(const Duration(days: 150)).year}-${goat.matingDate!.add(const Duration(days: 150)).month}-${goat.matingDate!.add(const Duration(days: 150)).day}'),
              Text('• Pregnancy Status: $pregnancyStatus'),
            ] else ...[
              const Text('• Not mated yet'),
            ],
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () => _updateMatingDate(goat),
              icon: const Icon(Icons.favorite, color: Colors.white, size: 18),
              label: Text(goat.matingDate != null ? 'Update Mating Date' : 'Record Mating Date'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.pink, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
            ),
          ],
          
          const SizedBox(height: 12),
          const Divider(),
          const Text('💊 HEALTH & DEWORMING', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 8),
          Text('• Status: $dewormingStatus', style: TextStyle(color: dewormingColor, fontWeight: FontWeight.w500)),
          if (goat.lastDeworming != null) ...[
            Text('• Last Deworming: ${goat.lastDeworming!.year}-${goat.lastDeworming!.month}-${goat.lastDeworming!.day}'),
            Text('• Next Due Date: ${goat.lastDeworming!.add(const Duration(days: 30)).year}-${goat.lastDeworming!.add(const Duration(days: 30)).month}-${goat.lastDeworming!.add(const Duration(days: 30)).day}'),
          ],
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: () => _updateDeworming(goat),
            icon: const Icon(Icons.medication, size: 18),
            label: const Text('Record Deworming'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
          ),
        ],
      ),
    );
  }
  
  void _showAddDialog() {
    final tagController = TextEditingController();
    final nameController = TextEditingController();
    final weightController = TextEditingController();
    String gender = 'Female';
    DateTime birthDate = DateTime.now();
    DateTime? matingDate;
    DateTime? lastDeworming;
    
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Add New Goat'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: tagController,
                    decoration: const InputDecoration(
                      labelText: 'Tag Number',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.tag),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Name',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.pets),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField(
                    value: gender,
                    items: const [
                      DropdownMenuItem(value: 'Female', child: Text('Female')),
                      DropdownMenuItem(value: 'Male', child: Text('Male')),
                    ],
                    onChanged: (v) => setDialogState(() => gender = v!),
                    decoration: const InputDecoration(
                      labelText: 'Gender',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.people),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: weightController,
                    decoration: const InputDecoration(
                      labelText: 'Weight (kg)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.monitor_weight),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    leading: const Icon(Icons.cake),
                    title: const Text('Birth Date'),
                    subtitle: Text('${birthDate.year}-${birthDate.month}-${birthDate.day}'),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: birthDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                      );
                      if (date != null) setDialogState(() => birthDate = date);
                    },
                  ),
                  if (gender == 'Female') ...[
                    const SizedBox(height: 8),
                    ListTile(
                      leading: const Icon(Icons.favorite, color: Colors.pink),
                      title: const Text('Mating Date (Optional)'),
                      subtitle: Text(matingDate != null
                          ? '${matingDate!.year}-${matingDate!.month}-${matingDate!.day}'
                          : 'Not set'),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                        );
                        if (date != null) setDialogState(() => matingDate = date);
                      },
                    ),
                  ],
                  const SizedBox(height: 8),
                  ListTile(
                    leading: const Icon(Icons.medication, color: Colors.green),
                    title: const Text('Last Deworming (Optional)'),
                    subtitle: Text(lastDeworming != null
                        ? '${lastDeworming!.year}-${lastDeworming!.month}-${lastDeworming!.day}'
                        : 'Not set'),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                      );
                      if (date != null) setDialogState(() => lastDeworming = date);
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
                onPressed: () {
                  if (tagController.text.isEmpty || nameController.text.isEmpty || weightController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please fill all required fields')),
                    );
                    return;
                  }
                  
                  final newGoat = GoatModel(
                    id: _generateId(),
                    tag: tagController.text,
                    name: nameController.text,
                    gender: gender,
                    weight: double.parse(weightController.text),
                    birthDate: birthDate,
                    matingDate: matingDate,
                    lastDeworming: lastDeworming,
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                  );
                  _addGoat(newGoat);
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('✅ Goat added! Synced to cloud.')),
                  );
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: const Text('Add Goat'),
              ),
            ],
          );
        },
      ),
    );
  }
  
  Future<void> _updateDeworming(GoatModel goat) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      goat.lastDeworming = date;
      goat.updatedAt = DateTime.now();
      await _updateGoat(goat);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Deworming date updated! Synced to cloud.')),
      );
    }
  }
  
  Future<void> _updateMatingDate(GoatModel goat) async {
    final date = await showDatePicker(
      context: context,
      initialDate: goat.matingDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      goat.matingDate = date;
      goat.updatedAt = DateTime.now();
      await _updateGoat(goat);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Mating date updated! Kidding in 150 days.')),
      );
    }
  }
  
  String _getPregnancyStatus(DateTime? matingDate) {
    if (matingDate == null) return 'Not mated';
    DateTime kiddingDate = matingDate.add(const Duration(days: 150));
    int daysLeft = kiddingDate.difference(DateTime.now()).inDays;
    if (daysLeft <= 0) return '🎉 Kidding due anytime!';
    if (daysLeft <= 30) return '🤰 Late pregnancy ($daysLeft days left)';
    if (daysLeft <= 90) return '🤰 Mid pregnancy ($daysLeft days left)';
    return '🤰 Early pregnancy ($daysLeft days left)';
  }
  
  String _getDewormingStatus(DateTime? lastDeworming) {
    if (lastDeworming == null) return '⚠️ NOT RECORDED';
    DateTime nextDate = lastDeworming.add(const Duration(days: 30));
    int daysLeft = nextDate.difference(DateTime.now()).inDays;
    if (daysLeft <= 0) return '🔴 OVERDUE';
    if (daysLeft <= 7) return '🟡 DUE IN $daysLeft DAYS';
    return '✅ OK - $daysLeft DAYS LEFT';
  }
  
  Color _getDewormingColor(DateTime? lastDeworming) {
    if (lastDeworming == null) return Colors.orange;
    DateTime nextDate = lastDeworming.add(const Duration(days: 30));
    int daysLeft = nextDate.difference(DateTime.now()).inDays;
    if (daysLeft <= 0) return Colors.red;
    if (daysLeft <= 7) return Colors.orange;
    return Colors.green;
  }
}
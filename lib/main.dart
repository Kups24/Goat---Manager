import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'models/goat_model.dart';
import 'widgets/weight_chart.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await Hive.initFlutter();
  Hive.registerAdapter(GoatModelAdapter());
  
  // Open the box
  await Hive.openBox<GoatModel>('goats_box');
  
  runApp(const GoatManagerApp());
}

class GoatManagerApp extends StatefulWidget {
  const GoatManagerApp({super.key});

  @override
  State<GoatManagerApp> createState() => _GoatManagerAppState();
}

class _GoatManagerAppState extends State<GoatManagerApp> {
  ThemeMode _themeMode = ThemeMode.light;
  
  @override
  void initState() {
    super.initState();
    _loadThemePreference();
  }
  
  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    final themeModeIndex = prefs.getInt('themeMode') ?? 0;
    setState(() {
      _themeMode = ThemeMode.values[themeModeIndex];
    });
  }
  
  Future<void> _saveThemePreference(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('themeMode', mode.index);
  }
  
  void toggleTheme() {
    setState(() {
      if (_themeMode == ThemeMode.light) {
        _themeMode = ThemeMode.dark;
      } else {
        _themeMode = ThemeMode.light;
      }
      _saveThemePreference(_themeMode);
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Goat Manager',
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.light(
          primary: Colors.green,
          secondary: Colors.green[700]!,
          surface: Colors.white,
          onSurface: Colors.black87,
        ),
        cardColor: Colors.white,
        scaffoldBackgroundColor: Colors.grey[50],
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.dark(
          primary: Colors.green,
          secondary: Colors.green[300]!,
          surface: Colors.grey[900]!,
          onSurface: Colors.white,
          onPrimary: Colors.white,
          onSecondary: Colors.white,
        ),
        cardColor: Colors.grey[850],
        scaffoldBackgroundColor: Colors.grey[950],
        dialogBackgroundColor: Colors.grey[850],
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
      ),
      themeMode: _themeMode,
      home: HomeScreen(onThemeToggle: toggleTheme),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomeScreen extends StatefulWidget {
  final VoidCallback onThemeToggle;
  
  const HomeScreen({super.key, required this.onThemeToggle});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Box<GoatModel> _goatsBox;
  bool _isLoading = true;
  
  final _tagController = TextEditingController();
  final _nameController = TextEditingController();
  final _weightController = TextEditingController();
  String _gender = 'Female';
  DateTime _birthDate = DateTime.now();
  DateTime? _matingDate;
  DateTime? _lastDeworming;
  
  @override
  void initState() {
    super.initState();
    _init();
  }
  
  Future<void> _init() async {
    _goatsBox = await Hive.openBox<GoatModel>('goats_box');
    setState(() {
      _isLoading = false;
    });
  }
  
  String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
  
  Future<String?> _savePhoto(File photo) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final imagePath = path.join(directory.path, 'goat_photos', fileName);
      
      final photoDir = Directory(path.join(directory.path, 'goat_photos'));
      if (!await photoDir.exists()) {
        await photoDir.create(recursive: true);
      }
      
      await photo.copy(imagePath);
      return imagePath;
    } catch (e) {
      print('Error saving photo: $e');
      return null;
    }
  }
  
  Future<void> _addWeightRecord(GoatModel goat) async {
    final weightController = TextEditingController();
    
    final newWeight = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Record New Weight'),
        content: TextField(
          controller: weightController,
          decoration: const InputDecoration(
            labelText: 'Weight (kg)',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.monitor_weight),
          ),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              final weight = double.tryParse(weightController.text);
              if (weight != null) {
                Navigator.pop(ctx, weight);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter a valid weight')),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    
    if (newWeight != null) {
      final history = goat.weightHistory ?? [];
      history.add({
        'date': DateTime.now().toIso8601String(),
        'weight': newWeight,
      });
      goat.weightHistory = history;
      goat.weight = newWeight;
      goat.updatedAt = DateTime.now();
      await goat.save();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Weight recorded! Check the chart.')),
      );
      setState(() {});
    }
  }
  
  Future<void> _takePhoto(GoatModel goat) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    
    if (pickedFile != null) {
      final photoPath = await _savePhoto(File(pickedFile.path));
      if (photoPath != null) {
        goat.photoPath = photoPath;
        goat.updatedAt = DateTime.now();
        await goat.save();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('📸 Photo saved!')),
        );
        setState(() {});
      }
    }
  }
  
  int _calculateAgeInMonths(DateTime birthDate) {
    int months = DateTime.now().month - birthDate.month;
    int years = DateTime.now().year - birthDate.year;
    return (years * 12) + months;
  }
  
  bool _isReadyForSlaughter(DateTime birthDate, double weight) {
    int ageMonths = _calculateAgeInMonths(birthDate);
    return ageMonths >= 6 && weight >= 25;
  }
  
  String _getPregnancyStatus(DateTime? matingDate) {
    if (matingDate == null) return 'Not mated';
    DateTime kiddingDate = matingDate.add(const Duration(days: 150));
    int daysLeft = kiddingDate.difference(DateTime.now()).inDays;
    if (daysLeft <= 0) return 'Kidding due anytime!';
    if (daysLeft <= 30) return 'Late pregnancy ($daysLeft days left)';
    if (daysLeft <= 90) return 'Mid pregnancy ($daysLeft days left)';
    return 'Early pregnancy ($daysLeft days left)';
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
  
  void _showSaveConfirmationPopup(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: const [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 12),
            Text('Saved Successfully!'),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
  
  void _addGoat() {
    if (_tagController.text.isEmpty || _nameController.text.isEmpty || _weightController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }
    
    final newGoat = GoatModel(
      id: _generateId(),
      tag: _tagController.text,
      name: _nameController.text,
      gender: _gender,
      weight: double.parse(_weightController.text),
      birthDate: _birthDate,
      matingDate: _matingDate,
      lastDeworming: _lastDeworming,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      weightHistory: [],
      photoPath: null,
    );
    
    _goatsBox.put(newGoat.id, newGoat);
    
    _tagController.clear();
    _nameController.clear();
    _weightController.clear();
    _matingDate = null;
    _lastDeworming = null;
    _gender = 'Female';
    _birthDate = DateTime.now();
    
    Navigator.pop(context);
    
    _showSaveConfirmationPopup('${newGoat.name} has been added to your herd and saved locally.');
    
    setState(() {});
  }
  
  void _deleteGoat(String id, String name) async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Goat'),
        content: Text('Are you sure you want to delete $name?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              await _goatsBox.delete(id);
              Navigator.pop(ctx);
              
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  title: Row(
                    children: const [
                      Icon(Icons.delete, color: Colors.orange, size: 28),
                      SizedBox(width: 12),
                      Text('Deleted Successfully'),
                    ],
                  ),
                  content: Text('$name has been removed from your herd.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('OK', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
              setState(() {});
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
  
  void _updateDeworming(GoatModel goat) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      goat.lastDeworming = date;
      goat.updatedAt = DateTime.now();
      await goat.save();
      
      _showSaveConfirmationPopup('Deworming record for ${goat.name} has been updated.');
      
      setState(() {});
    }
  }
  
  void _updateMatingDate(GoatModel goat) async {
    final date = await showDatePicker(
      context: context,
      initialDate: goat.matingDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      goat.matingDate = date;
      goat.updatedAt = DateTime.now();
      await goat.save();
      
      DateTime kiddingDate = date.add(const Duration(days: 150));
      
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: const [
              Icon(Icons.favorite, color: Colors.pink, size: 28),
              SizedBox(width: 12),
              Text('Mating Recorded!'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Mating date for ${goat.name} has been saved.'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.pink[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('📅 Expected Kidding Date:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('${kiddingDate.year}-${kiddingDate.month}-${kiddingDate.day}'),
                    const SizedBox(height: 4),
                    Text('(150 days from mating date)', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('OK', style: TextStyle(color: Colors.pink, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
      
      setState(() {});
    }
  }
  
  void _showAddDialog() {
    _matingDate = null;
    _lastDeworming = null;
    _gender = 'Female';
    _birthDate = DateTime.now();
    _tagController.clear();
    _nameController.clear();
    _weightController.clear();
    
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final isDarkMode = Theme.of(context).brightness == Brightness.dark;
          
          return AlertDialog(
            title: const Text('Add Goat'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _tagController,
                    style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
                    decoration: InputDecoration(
                      labelText: 'Tag Number',
                      labelStyle: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black54),
                      border: const OutlineInputBorder(),
                      prefixIcon: Icon(Icons.tag, color: isDarkMode ? Colors.white70 : Colors.black54),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _nameController,
                    style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
                    decoration: InputDecoration(
                      labelText: 'Name',
                      labelStyle: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black54),
                      border: const OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person, color: isDarkMode ? Colors.white70 : Colors.black54),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField(
                    value: _gender,
                    items: const [
                      DropdownMenuItem(value: 'Female', child: Text('Female')),
                      DropdownMenuItem(value: 'Male', child: Text('Male')),
                    ],
                    onChanged: (v) => setDialogState(() => _gender = v!),
                    decoration: InputDecoration(
                      labelText: 'Gender',
                      labelStyle: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black54),
                      border: const OutlineInputBorder(),
                      prefixIcon: Icon(Icons.people, color: isDarkMode ? Colors.white70 : Colors.black54),
                    ),
                    dropdownColor: isDarkMode ? Colors.grey[850] : Colors.white,
                    style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _weightController,
                    style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
                    decoration: InputDecoration(
                      labelText: 'Weight (kg)',
                      labelStyle: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black54),
                      border: const OutlineInputBorder(),
                      prefixIcon: Icon(Icons.monitor_weight, color: isDarkMode ? Colors.white70 : Colors.black54),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    leading: Icon(Icons.cake, color: isDarkMode ? Colors.white70 : Colors.black54),
                    title: Text('Birth Date', style: TextStyle(color: isDarkMode ? Colors.white : Colors.black)),
                    subtitle: Text('${_birthDate.year}-${_birthDate.month}-${_birthDate.day}',
                        style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black54)),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: _birthDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                      );
                      if (date != null) setDialogState(() => _birthDate = date);
                    },
                  ),
                  if (_gender == 'Female') ...[
                    const SizedBox(height: 8),
                    ListTile(
                      leading: Icon(Icons.favorite, color: isDarkMode ? Colors.pink[300] : Colors.pink),
                      title: Text('Mating Date (Optional)', style: TextStyle(color: isDarkMode ? Colors.white : Colors.black)),
                      subtitle: Text(_matingDate != null 
                          ? '${_matingDate!.year}-${_matingDate!.month}-${_matingDate!.day}' 
                          : 'Not set',
                          style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black54)),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                        );
                        if (date != null) setDialogState(() => _matingDate = date);
                      },
                    ),
                  ],
                  const SizedBox(height: 8),
                  ListTile(
                    leading: Icon(Icons.medication, color: isDarkMode ? Colors.green[300] : Colors.green),
                    title: Text('Last Deworming (Optional)', style: TextStyle(color: isDarkMode ? Colors.white : Colors.black)),
                    subtitle: Text(_lastDeworming != null 
                        ? '${_lastDeworming!.year}-${_lastDeworming!.month}-${_lastDeworming!.day}' 
                        : 'Not set',
                        style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black54)),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                      );
                      if (date != null) setDialogState(() => _lastDeworming = date);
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
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                child: const Text('ADD GOAT', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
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
        actions: [
          IconButton(
            icon: Icon(Theme.of(context).brightness == Brightness.light ? Icons.dark_mode : Icons.light_mode),
            onPressed: widget.onThemeToggle,
            tooltip: 'Toggle Theme',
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
                  Text('Data is saved locally on your device!', 
                       style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            );
          }
          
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
                              const Text('Ready for Slaughter'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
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
                              onPressed: () => _deleteGoat(goat.id, goat.name),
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
        onPressed: _showAddDialog,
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
          if (goat.photoPath != null)
            Center(
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      File(goat.photoPath!),
                      height: 150,
                      width: 150,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.error, size: 50);
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          
          const Text('📋 BASIC INFORMATION', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 8),
          Text('• Tag Number: ${goat.tag}'),
          Text('• Name: ${goat.name}'),
          Text('• Gender: ${goat.gender}'),
          Text('• Birth Date: ${goat.birthDate.year}-${goat.birthDate.month}-${goat.birthDate.day}'),
          Text('• Age: $ageMonths months ($ageDays days)'),
          Text('• Current Weight: ${goat.weight} kg'),
          Text('• Daily Feed: ${(goat.weight * 0.03).toStringAsFixed(2)} kg'),
          
          if ((goat.weightHistory != null && goat.weightHistory!.isNotEmpty) || goat.weight > 0)
            Column(
              children: [
                const SizedBox(height: 12),
                const Divider(),
                const Text('📊 WEIGHT HISTORY CHART', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 8),
                SizedBox(
                  height: 250,
                  child: WeightChart(goat: goat),
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () => _addWeightRecord(goat),
                  icon: const Icon(Icons.add_chart, size: 18),
                  label: const Text('Add Weight Record'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: () => _takePhoto(goat),
            icon: Icon(goat.photoPath != null ? Icons.camera_alt : Icons.camera, size: 18),
            label: Text(goat.photoPath != null ? 'Take New Photo' : 'Take Photo'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purple,
              foregroundColor: Colors.white,
            ),
          ),
          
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
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pink,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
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
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _updateDeworming(goat),
                  icon: const Icon(Icons.medication, size: 18),
                  label: const Text('Record Deworming'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
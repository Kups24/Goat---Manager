import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/goat.dart';

class AddGoatScreen extends StatefulWidget {
  final Goat? goat;
  const AddGoatScreen({super.key, this.goat});

  @override
  State<AddGoatScreen> createState() => _AddGoatScreenState();
}

class _AddGoatScreenState extends State<AddGoatScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _tagController;
  late TextEditingController _nameController;
  late TextEditingController _breedController;
  late TextEditingController _weightController;
  late TextEditingController _notesController;
  
  String _gender = 'Female';
  DateTime _birthDate = DateTime.now();
  DateTime? _lastDeworming;
  DateTime? _lastVaccine;
  DateTime? _matingDate;

  @override
  void initState() {
    super.initState();
    _tagController = TextEditingController(text: widget.goat?.tagNumber ?? '');
    _nameController = TextEditingController(text: widget.goat?.name ?? '');
    _breedController = TextEditingController(text: widget.goat?.breed ?? '');
    _weightController = TextEditingController(text: widget.goat?.weight?.toString() ?? '');
    _notesController = TextEditingController(text: widget.goat?.notes ?? '');
    
    if (widget.goat != null) {
      _gender = widget.goat!.gender;
      _birthDate = widget.goat!.birthDate;
      _lastDeworming = widget.goat!.lastDeworming;
      _lastVaccine = widget.goat!.lastVaccine;
      _matingDate = widget.goat!.matingDate;
    }
  }

  @override
  void dispose() {
    _tagController.dispose();
    _nameController.dispose();
    _breedController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveGoat() async {
    if (!_formKey.currentState!.validate()) return;

    final goat = Goat(
      id: widget.goat?.id,
      tagNumber: _tagController.text,
      name: _nameController.text,
      gender: _gender,
      breed: _breedController.text.isEmpty ? null : _breedController.text,
      birthDate: _birthDate,
      weight: double.parse(_weightController.text),
      lastDeworming: _lastDeworming,
      lastVaccine: _lastVaccine,
      matingDate: _matingDate,
      notes: _notesController.text.isEmpty ? null : _notesController.text,
    );

    if (widget.goat == null) {
      await DatabaseHelper.instance.insertGoat(goat);
    } else {
      await DatabaseHelper.instance.updateGoat(goat);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(widget.goat == null ? 'Goat added!' : 'Goat updated!')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.goat == null ? 'Add Goat' : 'Edit Goat'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _tagController,
              decoration: const InputDecoration(
                labelText: 'Tag Number *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.tag),
              ),
              validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.pets),
              ),
              validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField(
              value: _gender,
              items: const [
                DropdownMenuItem(value: 'Female', child: Text('Female')),
                DropdownMenuItem(value: 'Male', child: Text('Male')),
              ],
              onChanged: (v) => setState(() => _gender = v!),
              decoration: const InputDecoration(
                labelText: 'Gender',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _breedController,
              decoration: const InputDecoration(
                labelText: 'Breed',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _weightController,
              decoration: const InputDecoration(
                labelText: 'Weight (kg) *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.monitor_weight),
              ),
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v?.isEmpty ?? true) return 'Required';
                if (double.tryParse(v!) == null) return 'Enter a number';
                return null;
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.cake),
              title: const Text('Birth Date'),
              subtitle: Text(_birthDate.toString().split(' ')[0]),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _birthDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (date != null) setState(() => _birthDate = date);
              },
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.medication),
              title: const Text('Last Deworming'),
              subtitle: Text(_lastDeworming?.toString().split(' ')[0] ?? 'Not recorded'),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _lastDeworming ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (date != null) setState(() => _lastDeworming = date);
              },
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.vaccines),
              title: const Text('Last Vaccine'),
              subtitle: Text(_lastVaccine?.toString().split(' ')[0] ?? 'Not recorded'),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _lastVaccine ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (date != null) setState(() => _lastVaccine = date);
              },
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text('Last Mating Date'),
              subtitle: Text(_matingDate?.toString().split(' ')[0] ?? 'Not recorded'),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _matingDate ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (date != null) setState(() => _matingDate = date);
              },
            ),
            if (_matingDate != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.pregnant_woman),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Expected kidding: ${_matingDate!.add(const Duration(days: 150)).toString().split(' ')[0]}',
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saveGoat,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.all(16),
              ),
              child: Text(
                widget.goat == null ? 'Add Goat' : 'Update Goat',
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
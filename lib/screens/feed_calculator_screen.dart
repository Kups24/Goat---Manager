import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/goat.dart';

class FeedCalculatorScreen extends StatefulWidget {
  const FeedCalculatorScreen({super.key});

  @override
  State<FeedCalculatorScreen> createState() => _FeedCalculatorScreenState();
}

class _FeedCalculatorScreenState extends State<FeedCalculatorScreen> {
  List<Goat> _goats = [];
  String _selectedStage = 'Maintenance';
  bool _isLoading = true;
  
  final Map<String, double> _stageMultipliers = {
    'Maintenance': 0.03,
    'Growing Kid': 0.04,
    'Pregnant Doe': 0.035,
    'Lactating Doe': 0.05,
    'Breeding Buck': 0.03,
  };

  final Map<String, String> _stageDescriptions = {
    'Maintenance': 'Adult goats not pregnant or lactating',
    'Growing Kid': 'Young goats under 6 months',
    'Pregnant Doe': 'Last 6 weeks of pregnancy',
    'Lactating Doe': 'Does with nursing kids',
    'Breeding Buck': 'Adult males during breeding season',
  };

  @override
  void initState() {
    super.initState();
    _loadGoats();
  }

  Future<void> _loadGoats() async {
    setState(() {
      _isLoading = true;
    });
    final goats = await DatabaseHelper.instance.getAllGoats();
    setState(() {
      _goats = goats;
      _isLoading = false;
    });
  }

  double _calculateFeed(double weight, String stage) {
    final multiplier = _stageMultipliers[stage] ?? 0.03;
    return weight * multiplier;
  }

  String _getFeedRecommendation(String stage) {
    switch (stage) {
      case 'Growing Kid':
        return 'Growing kids need more protein. Feed 4% of body weight.';
      case 'Pregnant Doe':
        return 'Increase feed in last 6 weeks. Feed 3.5% of body weight.';
      case 'Lactating Doe':
        return 'Highest nutritional needs. Feed 5% of body weight.';
      case 'Breeding Buck':
        return 'Active bucks need extra energy. Feed 3% of body weight.';
      default:
        return 'Maintenance feeding for adult goats. Feed 3% of body weight.';
    }
  }

  @override
  Widget build(BuildContext context) {
    double totalFeed = 0;
    for (var goat in _goats) {
      totalFeed += _calculateFeed(goat.weight, _selectedStage);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Feed Calculator'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadGoats,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadGoats,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.calculate, size: 28, color: Colors.orange),
                                SizedBox(width: 8),
                                Text(
                                  'Daily Feed Calculator',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 16),
                            const Text(
                              'Select Production Stage:',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            DropdownButtonFormField(
                              value: _selectedStage,
                              items: _stageMultipliers.keys.map((stage) {
                                return DropdownMenuItem(
                                  value: stage,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        stage,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Text(
                                        _stageDescriptions[stage]!,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedStage = value!;
                                });
                              },
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.all(12),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.orange[50],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.orange[200]!),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                                    children: [
                                      Column(
                                        children: [
                                          const Text(
                                            'Total Goats',
                                            style: TextStyle(fontSize: 12, color: Colors.grey),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${_goats.length}',
                                            style: const TextStyle(
                                              fontSize: 36,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.orange,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Container(
                                        height: 40,
                                        width: 1,
                                        color: Colors.grey[300],
                                      ),
                                      Column(
                                        children: [
                                          const Text(
                                            'Total Feed/Day',
                                            style: TextStyle(fontSize: 12, color: Colors.grey),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${totalFeed.toStringAsFixed(1)} kg',
                                            style: const TextStyle(
                                              fontSize: 36,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.orange,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text('Weekly Total:', style: TextStyle(fontWeight: FontWeight.w500)),
                                        Text(
                                          '${(totalFeed * 7).toStringAsFixed(1)} kg',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text('Monthly Total:', style: TextStyle(fontWeight: FontWeight.w500)),
                                        Text(
                                          '${(totalFeed * 30).toStringAsFixed(1)} kg',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            color: Colors.green,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.info_outline, size: 20, color: Colors.blue),
                                SizedBox(width: 8),
                                Text(
                                  'How it works',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Feed = Body Weight × ${(_stageMultipliers[_selectedStage]! * 100).toInt()}%',
                              style: const TextStyle(fontSize: 13),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _getFeedRecommendation(_selectedStage),
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Feed Required Per Goat',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_goats.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(32),
                        alignment: Alignment.center,
                        child: Column(
                          children: [
                            const Icon(Icons.pets, size: 48, color: Colors.grey),
                            const SizedBox(height: 8),
                            Text(
                              'No goats yet',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Add goats from the home screen',
                              style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                            ),
                          ],
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _goats.length,
                        itemBuilder: (context, index) {
                          final goat = _goats[index];
                          final feed = _calculateFeed(goat.weight, _selectedStage);
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.orange[100],
                                child: Text(
                                  goat.name[0].toUpperCase(),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.orange,
                                  ),
                                ),
                              ),
                              title: Text('${goat.name} (${goat.tagNumber})'),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Weight: ${goat.weight.toStringAsFixed(1)} kg'),
                                  Text(
                                    'Age: ${goat.ageInMonths} months',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.orange[100],
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '${feed.toStringAsFixed(2)} kg',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const Text(
                                      '/ day',
                                      style: TextStyle(fontSize: 10),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Feed Calculator Help'),
              content: const SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('How to use:', style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    Text('1. Select the production stage of your goats'),
                    SizedBox(height: 4),
                    Text('2. The calculator will show total feed needed'),
                    SizedBox(height: 4),
                    Text('3. Each goat\'s individual feed is listed below'),
                    SizedBox(height: 16),
                    Text('Feed Guidelines:', style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    Text('• Maintenance: 3% of body weight'),
                    Text('• Growing: 4% of body weight'),
                    Text('• Pregnant: 3.5% of body weight (last 6 weeks)'),
                    Text('• Lactating: 5% of body weight'),
                    Text('• Breeding buck: 3% of body weight'),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Close'),
                ),
              ],
            ),
          );
        },
        icon: const Icon(Icons.help),
        label: const Text('Help'),
        backgroundColor: Colors.orange,
      ),
    );
  }
}
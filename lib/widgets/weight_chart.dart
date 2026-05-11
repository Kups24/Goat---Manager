import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/goat_model.dart';

class WeightChart extends StatelessWidget {
  final GoatModel goat;
  
  const WeightChart({super.key, required this.goat});

  @override
  Widget build(BuildContext context) {
    List<FlSpot> spots = [];
    
    spots.add(FlSpot(0, goat.weight));
    
    if (goat.weightHistory != null) {
      for (int i = 0; i < goat.weightHistory!.length; i++) {
        spots.add(FlSpot(
          (i + 1).toDouble(),
          goat.weightHistory![i]['weight'],
        ));
      }
    }
    
    FlSpot targetStart = FlSpot(0, 25);
    FlSpot targetEnd = FlSpot((spots.length - 1).toDouble(), 25);
    
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      height: 250,
      padding: const EdgeInsets.all(16),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(show: true),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  return Text('${value.toInt()} kg',
                      style: TextStyle(fontSize: 10, color: isDarkMode ? Colors.white70 : Colors.black54));
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value == 0) return const Text('Current');
                  return Text('Record ${value.toInt()}',
                      style: TextStyle(fontSize: 10, color: isDarkMode ? Colors.white70 : Colors.black54));
                },
              ),
            ),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: true),
          minX: 0,
          maxX: (spots.length - 1).toDouble(),
          minY: 0,
          maxY: (spots.map((s) => s.y).reduce((a, b) => a > b ? a : b) + 10),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: Colors.green,
              barWidth: 3,
              dotData: FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: Colors.green.withOpacity(0.1),
              ),
            ),
            LineChartBarData(
              spots: [targetStart, targetEnd],
              isCurved: false,
              color: Colors.red,
              barWidth: 2,
              dashArray: [5, 5],
              dotData: FlDotData(show: false),
              belowBarData: BarAreaData(show: false),
            ),
          ],
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  return LineTooltipItem(
                    '${spot.y.toStringAsFixed(1)} kg',
                    TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  );
                }).toList();
              },
            ),
          ),
        ),
      ),
    );
  }
}
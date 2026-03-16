import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/api_service.dart';
import '../widgets/bottom_nav.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  List _exercises   = [];
  int? _selectedId;
  List _weightData  = [];
  List _feelingData = [];
  bool _loading     = false;

  @override
  void initState() {
    super.initState();
    _loadExercises();
    _loadFeeling();
  }

  // Pomožna funkcija - dodaj jo v _AnalyticsScreenState
String _formatDatum(String raw) {
  try {
    // Vzame samo "03 Mar 2026" del iz "Tue, 03 Mar 2026 00:00:00 GMT"
    final parts = raw.split(' ');
    final day   = parts[1].padLeft(2, '0');
    final monthStr = parts[2];
    final year  = parts[3].substring(2); // "26"

    const months = {
      'Jan': '01', 'Feb': '02', 'Mar': '03', 'Apr': '04',
      'May': '05', 'Jun': '06', 'Jul': '07', 'Aug': '08',
      'Sep': '09', 'Oct': '10', 'Nov': '11', 'Dec': '12'
    };
    final month = months[monthStr] ?? '??';

    return '$day.$month.$year'; // npr. 03.03.26
  } catch (_) {
    return raw;
  }
}


  Future<void> _loadExercises() async {
    try {
      final data = await ApiService.getExercises();
      setState(() => _exercises = data);
    } catch (_) {}
  }

  Future<void> _loadWeight(int exerciseId) async {
    setState(() => _loading = true);
    try {
      final data = await ApiService.analyticsMaxWeight(exerciseId);
      setState(() => _weightData = data);
    } catch (_) {} finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _loadFeeling() async {
    try {
      final data = await ApiService.analyticsFeelingByDay();
      setState(() => _feelingData = data);
    } catch (_) {}
  }

List<FlSpot> _weightSpots() {
  return List.generate(_weightData.length, (i) {
    final val = double.parse(_weightData[i]['max_teza'].toString());
    return FlSpot(i.toDouble(), val);
  });
}

List<FlSpot> _feelingSpots() {
  return List.generate(_feelingData.length, (i) {
    final val = double.parse(_feelingData[i]['avg_pocutje'].toString());
    return FlSpot(i.toDouble(), val);
  });
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analitika'),
        automaticallyImplyLeading: false,
      ),
      bottomNavigationBar: const BottomNav(currentIndex: 2),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            // ---- TEŽA PO VAJAH ----
            const Text('Napredek teže po vaji',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              initialValue: _selectedId,
              hint: const Text('Izberi vajo'),
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: _exercises.map<DropdownMenuItem<int>>((e) {
                return DropdownMenuItem<int>(
                  value: e['id'] as int,
                  child: Text(e['naziv']),
                );
              }).toList(),
              onChanged: (val) {
                setState(() => _selectedId = val);
                if (val != null) _loadWeight(val);
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _weightData.isEmpty
                      ? const Center(child: Text('Ni podatkov'))
                      : LineChart(
                          LineChartData(
                            gridData: const FlGridData(show: true),
                            titlesData: FlTitlesData(
                              leftTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: true, reservedSize: 44),
                              ),
                              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 36,
                                  interval: 1,
                                  getTitlesWidget: (value, meta) {
                                    final i = value.toInt();
                                    if (i < 0 || i >= _weightData.length) return const SizedBox();
                                    final datum = _formatDatum(_weightData[i]['datum'].toString());
                                    return SideTitleWidget(
                                      axisSide: meta.axisSide,
                                      angle: 90 * 3.14159 / 180, // obrni za 90°
                                      child: Text(datum, style: const TextStyle(fontSize: 10)),
                                    );
                                  },
                                ),
                              ),
                            ),
                            lineBarsData: [
                              LineChartBarData(
                                spots: _weightSpots(),
                                isCurved: true,
                                color: const Color(0xFF6C63FF),
                                barWidth: 3,
                                dotData: const FlDotData(show: true),
                              ),
                            ],
                          ),
                        ),
            ),

            const SizedBox(height: 32),

            // ---- POČUTJE ----
            const Text('Povprečno počutje skozi čas',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: _feelingData.isEmpty
                  ? const Center(child: Text('Ni podatkov'))
                  : LineChart(
                      LineChartData(
                        minY: 1,
                        maxY: 5,
                        gridData: const FlGridData(show: true),
                        titlesData: FlTitlesData(
                          leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: true, reservedSize: 30),
                          ),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 36,
                              interval: 1,
                              getTitlesWidget: (value, meta) {
                                final i = value.toInt();
                                if (i < 0 || i >= _feelingData.length) return const SizedBox();
                                final datum = _formatDatum(_feelingData[i]['datum'].toString());
                                return SideTitleWidget(
                                  axisSide: meta.axisSide,
                                  angle: 90 * 3.14159 / 180, // obrni za 90°
                                  child: Text(datum, style: const TextStyle(fontSize: 10)),
                                );
                              },
                            ),
                          ),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: _feelingSpots(),
                            isCurved: true,
                            color: Colors.green,
                            barWidth: 3,
                            dotData: const FlDotData(show: true),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

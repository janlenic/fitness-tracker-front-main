import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/bottom_nav.dart';

class WorkoutDetailScreen extends StatefulWidget {
  final int workoutId;
  const WorkoutDetailScreen({super.key, required this.workoutId});

  @override
  State<WorkoutDetailScreen> createState() => _WorkoutDetailScreenState();
}

class _WorkoutDetailScreenState extends State<WorkoutDetailScreen> {
  List _sets = [];
  List _exercises = [];
  bool _loading = true;

  // Form controllers
  int? _selectedExerciseId;
  final _serijaCtrl    = TextEditingController();
  final _ponovitveCtrl = TextEditingController();
  final _tezaCtrl      = TextEditingController();
  int _pocutje = 3;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final sets      = await ApiService.getWorkoutDetail(widget.workoutId);
      final exercises = await ApiService.getExercises();
      setState(() { _sets = sets; _exercises = exercises; });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
      );
      }
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _addSet() async {
    if (_selectedExerciseId == null ||
        _serijaCtrl.text.isEmpty ||
        _ponovitveCtrl.text.isEmpty ||
        _tezaCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Izpolni vsa polja')),
      );
      return;
    }
    try {
      await ApiService.addSet(
        widget.workoutId,
        _selectedExerciseId!,
        int.parse(_serijaCtrl.text),
        int.parse(_ponovitveCtrl.text),
        double.parse(_tezaCtrl.text),
        pocutje: _pocutje,
      );
      _serijaCtrl.clear();
      _ponovitveCtrl.clear();
      _tezaCtrl.clear();
      setState(() => _pocutje = 3);
      _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
      );
      }
    }
  }

  Future<void> _deleteSet(int setId) async {
    try {
      await ApiService.deleteSet(setId);
      _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
      );
      }
    }
  }

  // Grupira sete po vajah
  Map<String, List> _groupByExercise() {
    final Map<String, List> grouped = {};
    for (final s in _sets) {
      final naziv = s['naziv'] ?? 'Neznana vaja';
      grouped.putIfAbsent(naziv, () => []).add(s);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final grouped = _groupByExercise();

    return Scaffold(
      appBar: AppBar(title: const Text('Podrobnosti vadbe')),
      bottomNavigationBar: const BottomNav(currentIndex: 0),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [

                  // ---- DODAJ SERIJO ----
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text('Dodaj serijo',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<int>(
                            initialValue: _selectedExerciseId,
                            hint: const Text('Izberi vajo'),
                            decoration: const InputDecoration(border: OutlineInputBorder()),
                            items: _exercises.map<DropdownMenuItem<int>>((e) {
                              return DropdownMenuItem<int>(
                                value: e['id'] as int,
                                child: Text(e['naziv']),
                              );
                            }).toList(),
                            onChanged: (val) => setState(() => _selectedExerciseId = val),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _serijaCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Serija',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _ponovitveCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Ponovitve',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _tezaCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Teža (kg)',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Text('Počutje: '),
                              Expanded(
                                child: Slider(
                                  value: _pocutje.toDouble(),
                                  min: 1,
                                  max: 5,
                                  divisions: 4,
                                  label: _pocutje.toString(),
                                  onChanged: (val) => setState(() => _pocutje = val.toInt()),
                                ),
                              ),
                              Text('$_pocutje/5'),
                            ],
                          ),
                          FilledButton.icon(
                            onPressed: _addSet,
                            icon: const Icon(Icons.add),
                            label: const Text('Dodaj'),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ---- SEZNAM SETOV PO VAJAH ----
                  if (grouped.isEmpty)
                    const Center(child: Text('Še ni serij. Dodaj prvo!'))
                  else
                    ...grouped.entries.map((entry) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(entry.key,
                                  style: const TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold,
                                      color: Color(0xFF6C63FF))),
                              const SizedBox(height: 8),
                              ...entry.value.map((s) {
                                return ListTile(
                                  dense: true,
                                  title: Text(
                                      'Serija ${s['serija']}: ${s['ponovitve']} × ${double.parse(s['teza_kg'].toString())} kg'),
                                  subtitle: Text('Počutje: ${s['pocutje'] ?? '-'}/5'),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                                    onPressed: () => _deleteSet(s['set_id']),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
    );
  }
}

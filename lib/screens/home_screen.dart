import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/api_service.dart';
import '../widgets/bottom_nav.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List _workouts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadWorkouts();
  }

  Future<void> _loadWorkouts() async {
    try {
      final data = await ApiService.getWorkouts();
      setState(() { _workouts = data; });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
        );
      }
    } finally {
      setState(() { _loading = false; });
    }
  }

  Future<void> _deleteWorkout(int id) async {
    try {
      await ApiService.deleteWorkout(id);
      _loadWorkouts();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Moje vadbe'),
        automaticallyImplyLeading: false,
      ),
      bottomNavigationBar: const BottomNav(currentIndex: 0),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _workouts.isEmpty
              ? const Center(child: Text('Še nimaš vadb. Dodaj prvo!'))
              : RefreshIndicator(
                  onRefresh: _loadWorkouts,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _workouts.length,
                    itemBuilder: (context, index) {
                      final w = _workouts[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: const Icon(Icons.fitness_center, color: Color(0xFF6C63FF)),
                          title: Text(w['datum'] ?? ''),
                          subtitle: Text(w['opomba'] ?? 'Brez opombe'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('${w['stevilo_serij']} serij',
                                  style: const TextStyle(color: Colors.grey)),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _deleteWorkout(w['id']),
                              ),
                            ],
                          ),
                          onTap: () => context.go('/workout/${w['id']}'),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

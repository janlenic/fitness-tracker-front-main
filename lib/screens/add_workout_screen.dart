import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../widgets/bottom_nav.dart';

class AddWorkoutScreen extends StatefulWidget {
  const AddWorkoutScreen({super.key});

  @override
  State<AddWorkoutScreen> createState() => _AddWorkoutScreenState();
}

class _AddWorkoutScreenState extends State<AddWorkoutScreen> {
  final _opombaCtrl = TextEditingController();
  DateTime _datum = DateTime.now();
  bool _loading = false;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _datum,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _datum = picked);
  }

  Future<void> _create() async {
    setState(() => _loading = true);
    try {
      final workout = await ApiService.createWorkout(
        DateFormat('yyyy-MM-dd').format(_datum),
        opomba: _opombaCtrl.text.trim().isEmpty ? null : _opombaCtrl.text.trim(),
      );
      if (mounted) context.go('/workout/${workout['id']}');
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nova vadba'),
        automaticallyImplyLeading: false,
      ),
      bottomNavigationBar: const BottomNav(currentIndex: 1),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(color: Colors.grey)),
              leading: const Icon(Icons.calendar_today),
              title: Text(DateFormat('dd. MM. yyyy').format(_datum)),
              trailing: const Icon(Icons.edit),
              onTap: _pickDate,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _opombaCtrl,
              decoration: const InputDecoration(
                labelText: 'Opomba (npr. dan za noge)',
                prefixIcon: Icon(Icons.note),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _loading ? null : _create,
              icon: const Icon(Icons.add),
              label: _loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Ustvari vadbo'),
            ),
          ],
        ),
      ),
    );
  }
}

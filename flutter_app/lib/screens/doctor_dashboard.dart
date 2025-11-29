import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class DoctorDashboard extends StatefulWidget {
  const DoctorDashboard({super.key});

  @override
  State<DoctorDashboard> createState() => _DoctorDashboardState();
}

class _DoctorDashboardState extends State<DoctorDashboard> {
  List<dynamic> _queue = [];
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _refreshQueue();
    // Simple polling for MVP instead of full WebSocket implementation in Flutter
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _refreshQueue());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refreshQueue() async {
    final data = await ApiService.getQueue();
    setState(() {
      _queue = data;
    });
  }

  Future<void> _updateStatus(int id, String status) async {
    await ApiService.updateStatus(id, status);
    _refreshQueue();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Doctor Dashboard')),
      body: ListView.builder(
        itemCount: _queue.length,
        itemBuilder: (context, index) {
          final item = _queue[index];
          final isWaiting = item['status'] == 'waiting';
          final isInProgress = item['status'] == 'in_progress';

          return Card(
            color: isInProgress ? Colors.pink.shade50 : null,
            child: ListTile(
              title: Text('${item['patient_name']} (${item['triage_result']})'),
              subtitle: Text(item['complaint']),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isWaiting)
                    ElevatedButton(
                      onPressed: () => _updateStatus(item['id'], 'in_progress'),
                      child: const Text('Call'),
                    ),
                  if (isInProgress)
                    ElevatedButton(
                      onPressed: () => _updateStatus(item['id'], 'done'),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      child: const Text('Done'),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

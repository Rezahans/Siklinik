import 'package:flutter/material.dart';
import '../services/api_service.dart';

class PatientHome extends StatefulWidget {
  const PatientHome({super.key});

  @override
  State<PatientHome> createState() => _PatientHomeState();
}

class _PatientHomeState extends State<PatientHome> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Clinic AI - Patient'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Booking & Screen'),
            Tab(text: 'Live Queue'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          BookingTab(),
          QueueTab(),
        ],
      ),
    );
  }
}

class BookingTab extends StatefulWidget {
  const BookingTab({super.key});

  @override
  State<BookingTab> createState() => _BookingTabState();
}

class _BookingTabState extends State<BookingTab> {
  final _nameCtrl = TextEditingController();
  final _nikCtrl = TextEditingController();
  final _complaintCtrl = TextEditingController();
  bool _isLoading = false;

  void _submit() async {
    if (_nameCtrl.text.isEmpty || _complaintCtrl.text.isEmpty) return;

    setState(() => _isLoading = true);
    final success = await ApiService.createAppointment(
      _nameCtrl.text,
      _nikCtrl.text,
      _complaintCtrl.text,
    );
    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Booking Successful!')));
      _nameCtrl.clear();
      _nikCtrl.clear();
      _complaintCtrl.clear();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Booking Failed')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Nama Lengkap')),
          TextField(controller: _nikCtrl, decoration: const InputDecoration(labelText: 'NIK (Opsional)')),
          TextField(
            controller: _complaintCtrl,
            decoration: const InputDecoration(labelText: 'Keluhan (AI Screening)'),
            maxLines: 3,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _isLoading ? null : _submit,
            child: _isLoading ? const CircularProgressIndicator() : const Text('Daftar & Screening'),
          ),
        ],
      ),
    );
  }
}

class QueueTab extends StatelessWidget {
  const QueueTab({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: ApiService.getQueue(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final queue = snapshot.data ?? [];
        if (queue.isEmpty) return const Center(child: Text('Antrian Kosong'));

        return ListView.builder(
          itemCount: queue.length,
          itemBuilder: (context, index) {
            final item = queue[index];
            return ListTile(
              leading: CircleAvatar(child: Text('${index + 1}')),
              title: Text(item['patient_name']),
              subtitle: Text('Status: ${item['status']}'),
              trailing: item['status'] == 'in_progress'
                  ? const Chip(label: Text('Dipanggil'), backgroundColor: Colors.pinkAccent)
                  : null,
            );
          },
        );
      },
    );
  }
}

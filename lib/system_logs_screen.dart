import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'models.dart';
import 'firestore_service.dart';

class SystemLogsScreen extends StatefulWidget {
  const SystemLogsScreen({super.key});

  @override
  State<SystemLogsScreen> createState() => _SystemLogsScreenState();
}

class _SystemLogsScreenState extends State<SystemLogsScreen> {
  final FirestoreService store = FirestoreService();

  List<Map<String, dynamic>> logs = [];
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    loadLogs();
  }

  void loadLogs() async {
    try {
      logs = await store.getLogs();
      errorMessage = '';
    } catch (e) {
      debugPrint('Load logs error: $e');
      errorMessage = 'Could not load the logs.';
    }

    if (!mounted) return;
    setState(() {
      isLoading = false;
    });
  }

  // Turns the saved time into words, for example: 21 September 2026  14:05
  String timeText(dynamic value) {
    if (value is Timestamp) {
      DateTime t = value.toDate();
      String hour = t.hour.toString().padLeft(2, '0');
      String minute = t.minute.toString().padLeft(2, '0');
      return '${dateToText(t)}  $hour:$minute';
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    Widget body;

    if (isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (errorMessage != '') {
      body = Center(child: Text(errorMessage));
    } else if (logs.isEmpty) {
      body = Center(
        child: Text(
          useFirebase
              ? 'No log entries yet.'
              : 'Logs are available when Firebase is switched on.',
          style: const TextStyle(color: Colors.grey),
        ),
      );
    } else {
      body = ListView.builder(
        itemCount: logs.length,
        itemBuilder: (context, index) {
          var log = logs[index];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.history, color: Colors.blue),
              title: Text((log['action'] ?? '').toString()),
              subtitle: Text(
                '${log['user'] ?? 'Unknown'}  •  ${timeText(log['time'])}',
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('System Logs'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                isLoading = true;
              });
              loadLogs();
            },
          ),
        ],
      ),
      body: body,
    );
  }
}
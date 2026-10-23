import 'package:flutter/material.dart';
import 'models.dart';
import 'manage_users_screen.dart';
import 'system_logs_screen.dart';
import 'edit_new_patient_records_screen.dart';
import 'firestore_service.dart';
import 'ai_service.dart';
import 'app_logo.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  final FirestoreService store = FirestoreService();

  // One big button on the dashboard
  Widget adminButton(String title, IconData icon, VoidCallback onTap) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Colors.blue, size: 32),
        title: Text(title, style: const TextStyle(fontSize: 18)),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }

  void openScreen(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
  }

  // Adds the four sample patients to Firestore (handy for a demo)
  void addSamples() async {
    if (useFirebase == false) {
      AppFeedback.showWarning(context, 'Firebase is switched off in models.dart.');
      return;
    }

    try {
      int added = await store.addSamplePatients();
      await store.addLog('Added sample patients');
      if (!mounted) return;
      if (added == 0) {
        AppFeedback.showWarning(context, 'The sample patients already exist.');
      } else {
        AppFeedback.showSuccess(context, '$added sample patients added.');
      }
    } catch (e) {
      debugPrint('Sample patients error: $e');
      if (!mounted) return;
      AppFeedback.showError(context, 'Could not add the sample patients.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pop(context); // goes back to the login screen
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // The MediBrief logo
            const AppLogo(size: 90),
            const SizedBox(height: 8),
            Text(
              'Signed in as ${loggedInName.isEmpty ? 'Administrator' : loggedInName}',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            adminButton(
              'Manage User Accounts',
              Icons.people,
              () => openScreen(const ManageUsersScreen()),
            ),
            adminButton(
              'View System Logs',
              Icons.list_alt,
              () => openScreen(const SystemLogsScreen()),
            ),
            adminButton(
              'Edit Patient Records',
              Icons.edit_document,
              () => openScreen(const EditPatientRecordsScreen()),
            ),
            adminButton(
              'Add Sample Patients (demo)',
              Icons.playlist_add,
              addSamples,
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'models.dart';
import 'login_screen.dart';
import 'new_patient_screen.dart';
import 'appointment_assistant_screen.dart';
import 'ai_summary_screen.dart';
import 'medical_history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String searchQuery = '';

  int countAppointments() {
    int total = 0;

    for (Patient patient in patients) {
      total += patient.appointments.length;
    }

    return total;
  }

  void logOut() {
    loggedInName = '';
    loggedInRole = '';

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
    );
  }

  void openScreen(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    ).then((value) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  void openPatientMenu(Patient patient) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return SimpleDialog(
          title: Text(patient.name),
          children: [
            SimpleDialogOption(
              onPressed: () {
                Navigator.pop(dialogContext);
                openScreen(
                  AppointmentAssistantScreen(patient: patient),
                );
              },
              child: const ListTile(
                leading: Icon(Icons.calendar_month),
                title: Text('Book a Follow-up Appointment'),
              ),
            ),
            SimpleDialogOption(
              onPressed: () {
                Navigator.pop(dialogContext);
                openScreen(
                  AiSummaryScreen(patient: patient),
                );
              },
              child: const ListTile(
                leading: Icon(Icons.summarize),
                title: Text('AI Patient Summary'),
              ),
            ),
            SimpleDialogOption(
              onPressed: () {
                Navigator.pop(dialogContext);
                openScreen(
                  MedicalHistoryScreen(patient: patient),
                );
              },
              child: const ListTile(
                leading: Icon(Icons.history),
                title: Text('Medical History'),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget statBox(String title, int value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.blue.shade700, size: 25),
            const SizedBox(height: 8),
            Text(
              '$value',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Find patients matching the search text.
    final filteredPatients = patients.where((patient) {
      final name = patient.name.toLowerCase();
      final recordNumber = patient.recordNumber.toLowerCase();

      return name.contains(searchQuery) ||
          recordNumber.contains(searchQuery);
    }).toList();

    // Display the newest entries first.
    final recentPatients = filteredPatients.reversed.toList();

    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          openScreen(const NewPatientScreen());
        },
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        tooltip: 'Add New Patient',
        child: const Icon(Icons.person_add),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top header.
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.description,
                      color: Colors.blue.shade700,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'MediBrief',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Clinical Workspace',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: logOut,
                    tooltip: 'Log Out',
                    icon: const Icon(Icons.logout),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Welcome message.
              Text(
                'Welcome back, '
                '${loggedInName.isEmpty ? 'User' : loggedInName}',
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'Role: ${loggedInRole.isEmpty ? 'Staff' : loggedInRole}',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 24),

              // Dashboard statistics.
              Row(
                children: [
                  statBox('Patients', patients.length, Icons.people),
                  const SizedBox(width: 10),
                  statBox(
                    'Appointments',
                    countAppointments(),
                    Icons.calendar_month,
                  ),
                  const SizedBox(width: 10),
                  statBox('Staff', users.length, Icons.badge),
                ],
              ),

              const SizedBox(height: 28),

              // Add New Patient button.
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    openScreen(const NewPatientScreen());
                  },
                  icon: const Icon(Icons.person_add),
                  label: const Text('Add New Patient'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Patient search section.
              const Text(
                'Patient Search',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              TextField(
                onChanged: (value) {
                  setState(() {
                    searchQuery = value.trim().toLowerCase();
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search name or record number',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            setState(() {
                              searchQuery = '';
                            });
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: Colors.grey.shade300,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Recent Patients heading.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Patients',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${filteredPatients.length} found',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Patient list or no-results message.
              if (recentPatients.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 45,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'No patients found.',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Try another name or record number.',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ListView.builder(
                  itemCount: recentPatients.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final patient = recentPatients[index];

                    String subtitle =
                        '${patient.recordNumber} • ${patient.ward}';

                    if (patient.appointments.isNotEmpty) {
                      final latestAppointment =
                          patient.appointments.last;

                      subtitle +=
                          '\nLast appointment: '
                          '${dateToText(latestAppointment.date)}';
                    }

                    return Card(
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 10),
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: Colors.grey.shade200,
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue.shade50,
                          child: Icon(
                            Icons.person,
                            color: Colors.blue.shade700,
                          ),
                        ),
                        title: Text(
                          patient.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(subtitle),
                        ),
                        isThreeLine: patient.appointments.isNotEmpty,
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          openPatientMenu(patient);
                        },
                      ),
                    );
                  },
                ),

              const SizedBox(height: 16),

              Text(
                'Select a patient to access appointments, '
                'AI summary and medical history.',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 70),
            ],
          ),
        ),
      ),
    );
  }
}

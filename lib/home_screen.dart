import 'package:flutter/material.dart';

import 'models.dart';
import 'login_screen.dart';
import 'new_patient_screen.dart';
import 'patient_profile_screen.dart';
import 'patients_screen.dart';
import 'appointments_screen.dart';
import 'staff_screen.dart';
import 'auth_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String searchQuery = '';

  // Doctors review the AI summaries. Everyone else is a nurse here.
  bool get isDoctor => loggedInRole == 'Doctor';

  int countAppointments() {
    int total = 0;

    for (Patient patient in patients) {
      total += patient.appointments.length;
    }

    return total;
  }

  void logOut() async {
    // Sign out of Firebase too
    if (useFirebase == true) {
      await AuthService().logout();
    }

    loggedInName = '';
    loggedInRole = '';

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
    );
  }

  // Opens a screen, then redraws this one when we come back
  // (so the counts and the patient list are always up to date)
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

  // Opens the New Patient screen. When a patient is created, the screen
  // sends the new patient back, and we open that patient's profile.
  void openNewPatient() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const NewPatientScreen()),
    );

    if (!mounted) return;
    setState(() {});

    if (result is Patient) {
      openScreen(PatientProfileScreen(patient: result));
    }
  }

  Widget statBox(
    String title,
    int value,
    IconData icon, {
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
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
      ),
    );
  }

  // Does this patient have an AI summary that no doctor has reviewed yet?
  bool needsReview(Patient patient) {
    return patient.summary != '' && patient.summaryReviewed == false;
  }

  // One patient in a list
  Widget patientCard(Patient patient) {
    String subtitle = '${patient.recordNumber} • ${patient.ward}';

    if (patient.appointments.isNotEmpty) {
      final latestAppointment = patient.appointments.last;

      subtitle += '\nLast appointment: '
          '${dateToText(latestAppointment.date)}';
    }

    bool waiting = isDoctor && needsReview(patient);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      color: waiting ? Colors.orange.shade50 : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: waiting ? Colors.orange.shade200 : Colors.grey.shade200,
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(subtitle),
              if (waiting)
                Text(
                  'AI summary awaiting your review',
                  style: TextStyle(
                    color: Colors.orange.shade900,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          // Opens the patient's profile
          openScreen(PatientProfileScreen(patient: patient));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredPatients = patients.where((patient) {
      final name = patient.name.toLowerCase();
      final recordNumber = patient.recordNumber.toLowerCase();

      return name.contains(searchQuery) ||
          recordNumber.contains(searchQuery);
    }).toList();

    final recentPatients = filteredPatients.reversed.toList();

    // The patients waiting for the doctor (newest first)
    final waitingPatients =
        patients.where((patient) => needsReview(patient)).toList().reversed.toList();

    return Scaffold(
      backgroundColor: Colors.white,
      // Only nurses register patients
      floatingActionButton: isDoctor
          ? null
          : FloatingActionButton(
              onPressed: openNewPatient,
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

              // The three cards. Each one opens its own screen.
              Row(
                children: [
                  statBox(
                    'Patients',
                    patients.length,
                    Icons.people,
                    onTap: () => openScreen(const PatientsScreen()),
                  ),
                  const SizedBox(width: 10),
                  statBox(
                    'Appointments',
                    countAppointments(),
                    Icons.calendar_month,
                    onTap: () => openScreen(const AppointmentsScreen()),
                  ),
                  const SizedBox(width: 10),
                  statBox(
                    'Staff',
                    users.length,
                    Icons.badge,
                    onTap: () => openScreen(const StaffScreen()),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // NURSES: the button to register a patient
              if (isDoctor == false)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: openNewPatient,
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

              // DOCTORS: the AI summaries waiting for review
              if (isDoctor) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Awaiting Your Review',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${waitingPatients.length} patients',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (waitingPatients.isEmpty)
                  Text(
                    'No AI summaries are waiting for review.',
                    style: TextStyle(color: Colors.grey.shade600),
                  )
                else
                  ...waitingPatients.map((patient) => patientCard(patient)),
              ],

              const SizedBox(height: 24),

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
                          isDoctor
                              ? 'Patients appear here once a nurse registers them.'
                              : 'Add a patient with the + button.',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...recentPatients.map((patient) => patientCard(patient)),

              const SizedBox(height: 16),

              Text(
                isDoctor
                    ? 'Tap a patient to read the AI summary, write a note, '
                        'book a follow-up or see the medical history.'
                    : 'Tap a patient to see their profile, edit their '
                        'information, book a follow-up or see the medical history.',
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
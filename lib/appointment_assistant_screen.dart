import 'package:flutter/material.dart';
import 'models.dart';
import 'appointment_confirmation_screen.dart';

// APPOINTMENT ASSISTANT SCREEN

class AppointmentAssistantScreen extends StatefulWidget {
  final Patient patient; // the patient this screen is about

  const AppointmentAssistantScreen({super.key, required this.patient});

  @override
  State<AppointmentAssistantScreen> createState() =>
      _AppointmentAssistantScreenState();
}

class _AppointmentAssistantScreenState
    extends State<AppointmentAssistantScreen> {
  // The suggested appointment (the user can change these with edit button)
  DateTime date = DateTime.now();
  String time = '10:30 AM';
  String type = 'Follow-up Review';
  String reason = '';

  bool followUpFound = false; // did the "AI" find a follow-up request?
  bool editing = false; // is Edit mode switched on?

  // Notebooks for the two text boxes that show in Edit mode
  final typeController = TextEditingController();
  final reasonController = TextEditingController();

  // The FAKE AI.
  int findWeeks(String note) {
    int found = 0;
    for (int weeks = 1; weeks <= 12; weeks++) {
      if (note.contains('$weeks week')) {
        found = weeks;
      }
    }
    return found;
  }

  // initState runs once, when the screen opens
  @override
  void initState() {
    super.initState();

    int weeks = findWeeks(widget.patient.doctorsNote);

    if (weeks > 0) {
      followUpFound = true;
      // today + (weeks x 7 days)
      date = DateTime.now().add(Duration(days: weeks * 7));
    } else {
      // Nothing found, so we start with a date one week from today
      date = DateTime.now().add(const Duration(days: 7));
    }

    reason = '${widget.patient.diagnosis} follow-up';
    typeController.text = type;
    reasonController.text = reason;
  }

  // Opens the calendar pop-up.
  // .then(...) runs when the user has chosen a date.
  void pickDate() {
    DateTime today = DateTime.now();
    DateTime startOfToday = DateTime(today.year, today.month, today.day);

    showDatePicker(
      context: context,
      initialDate: date,
      firstDate: startOfToday,
      lastDate: today.add(const Duration(days: 365)),
    ).then((picked) {
      // picked is empty if the user pressed Cancel
      if (picked != null) {
        setState(() {
          date = picked;
        });
      }
    });
  }

  // Opens the clock pop-up
  void pickTime() {
    showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 30),
    ).then((picked) {
      if (picked != null) {
        setState(() {
          time = picked.format(context); //example '10:30 AM'
        });
      }
    });
  }

  // The Edit / Done button
  void toggleEdit() {
    setState(() {
      if (editing == true) {
        // Leaving Edit mode: keep what was typed
        type = typeController.text.trim();
        reason = reasonController.text.trim();
      }
      editing = !editing; // flip true <-> false
    });
  }

  // The Confirm button(which will then go to the 'Confirm Appointment'screen)
  void confirm() {
    if (editing == true) {
      type = typeController.text.trim();
      reason = reasonController.text.trim();
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ConfirmAppointmentScreen(
          patient: widget.patient,
          date: date,
          time: time,
          type: type,
          reason: reason,
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // SMALL RECIPES (functions that return a piece of the screen)
  // ----------------------------------------------------------

  // A light blue box with a small grey label and a bold value.
  // onTap is optional: if given, the box can be tapped.
  // small is optional: an extra grey line under the value.
  Widget infoBox(String label, String value,
      {VoidCallback? onTap, String small = ''}) {
    // Build the list of things inside the box
    List<Widget> items = [
      Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        value,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    ];

    // Only add the small grey line if there is text for it
    if (small != '') {
      items.add(const SizedBox(height: 4));
      items.add(
        Text(small, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      );
    }

    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blue.shade100),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: items,
        ),
      ),
    );
  }

  // A text box with a small label (used in Edit mode)
  Widget textInput(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: controller,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.blue.shade50,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.blue.shade100),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.blue.shade100),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // The bar under the follow-up box: green if the AI found a request,
  // orange if it did not
  Widget statusBar() {
    if (followUpFound == true) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(Icons.check, color: Colors.green.shade700, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'AI detected a follow-up request',
                style: TextStyle(color: Colors.green.shade800),
              ),
            ),
          ],
        ),
      );
    }

    // This part runs only when followUpFound is false
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.orange.shade800, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'No follow-up request found in the notes. Tap Edit to choose a date yourself.',
              style: TextStyle(color: Colors.orange.shade900),
            ),
          ),
        ],
      ),
    );
  }

  // The date box: tappable in Edit mode
  Widget dateBox() {
    if (editing == true) {
      return infoBox(
        'SUGGESTED APPOINTMENT  (tap to change)',
        dateToText(date),
        onTap: pickDate,
      );
    }
    return infoBox('SUGGESTED APPOINTMENT', dateToText(date));
  }

  // The time box only shows in Edit mode
  Widget timeBox() {
    if (editing == true) {
      return infoBox(
        'APPOINTMENT TIME  (tap to change)',
        time,
        onTap: pickTime,
      );
    }
    return const SizedBox(); // an empty, invisible box
  }

  // The type box: a text box in Edit mode, a normal box otherwise
  Widget typeBox() {
    if (editing == true) {
      return textInput('APPOINTMENT TYPE', typeController);
    }
    return infoBox('APPOINTMENT TYPE', type);
  }

  // The reason box: same idea
  Widget reasonBox() {
    if (editing == true) {
      return textInput('REASON', reasonController);
    }
    return infoBox('REASON', reason);
  }

  
  // THE SCREEN

  @override
  Widget build(BuildContext context) {
    var p = widget.patient;

    // What to show in the follow-up instruction box
    String instruction = p.doctorsNote;
    if (instruction == '') {
      instruction = 'No follow-up instruction found';
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue.shade700,
        title: const Text('Appointments'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Appointment Assistant',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                "MediBrief uses information from the patient's records to find possible follow-up appointments.",
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),

              infoBox('PATIENT', p.name, small: 'Patient ID: ${p.recordNumber}'),
              infoBox(
                'EXTRACTED FOLLOW-UP INSTRUCTION',
                instruction,
                small: "Source: Doctor's Note",
              ),

              statusBar(),

              dateBox(),
              timeBox(),
              typeBox(),
              reasonBox(),

              // The orange warning box
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.orange.shade800,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Suggested appointments must be confirmed by the user before being saved.',
                        style: TextStyle(
                          color: Colors.orange.shade900,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // The two buttons side by side
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: OutlinedButton(
                        onPressed: toggleEdit,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.blue.shade700,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          editing ? 'DONE' : 'EDIT',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        onPressed: confirm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue.shade600,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'CONFIRM',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
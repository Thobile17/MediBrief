import 'package:flutter/material.dart';
import 'models.dart';

// The New Patient Entry screen
// It is "Stateful" because the dropdowns and the error message change.
class NewPatientScreen extends StatefulWidget {
  const NewPatientScreen({super.key});

  @override
  State<NewPatientScreen> createState() => _NewPatientScreenState();
}

class _NewPatientScreenState extends State<NewPatientScreen> {
  // Notebooks for the text boxes
  final nameController = TextEditingController();
  final dobController = TextEditingController();
  final recordController = TextEditingController();
  final notesController = TextEditingController();

  // What is currently chosen in the two dropdowns
  String selectedWard = 'Cardiology';
  String selectedType = 'Lab Report';

  // The red message ('' means nothing to show)
  String errorMessage = '';

  // This runs when "Create Patient Entry" is pressed
  void createPatient() {
    String name = nameController.text.trim();
    String dob = dobController.text.trim();
    String record = recordController.text.trim();

    // Name and date of birth must be filled in
    if (name == '' || dob == '') {
      setState(() {
        errorMessage = 'Please enter the patient name and date of birth';
      });
      return;
    }

    // If no record number was typed, make one ourselves
    if (record == '') {
      record = 'MB-${1000 + patients.length}';
    }

    // Record numbers must be different for every patient
    for (var p in patients) {
      if (p.recordNumber == record) {
        setState(() {
          errorMessage = 'That record number already exists';
        });
        return;
      }
    }

    // Make the new patient and add it to the list
    Patient newPatient = Patient(
      name,
      dob,
      record,
      selectedWard,
      selectedType,
      notesController.text.trim(),
      'Not recorded', // diagnosis (a doctor adds this later)
      'Not recorded', // medication
      'No allergies recorded', // allergies
      '', // doctor's note (empty until a doctor writes one)
      [], // history (an empty list until records are added)
    );
    patients.add(newPatient);

    // Show a message and go back to the home screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Patient created')),
    );
    Navigator.pop(context);
  }

  // One recipe for how our text boxes look
  InputDecoration boxStyle(String hint, {Widget? icon}) {
    return InputDecoration(
      hintText: hint,
      suffixIcon: icon,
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
    );
  }

  // One recipe for the bold blue label above each box
  Widget label(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 6),
      child: Text(
        text,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.blue.shade700,
        ),
      ),
    );
  }

  // One recipe for the box drawn around a dropdown
  BoxDecoration dropdownLook() {
    return BoxDecoration(
      color: Colors.blue.shade50,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.blue.shade100),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue.shade700,
        title: const Text(
          'New Patient Entry',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The light blue banner at the top
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.person_add_alt_1,
                        color: Colors.blue.shade700,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Manual Registration',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade700,
                            ),
                          ),
                          const Text(
                            'Add patient profile to clinical database',
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Full name
              label('Patient Full Name'),
              TextField(
                controller: nameController,
                decoration: boxStyle(
                  'e.g. Jameson Carter',
                  icon: const Icon(Icons.person_outline, color: Colors.grey),
                ),
              ),

              // Date of birth and record number side by side
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        label('Date of Birth'),
                        TextField(
                          controller: dobController,
                          keyboardType: TextInputType.datetime,
                          decoration: boxStyle(
                            'YYYY-MM-DD',
                            icon: const Icon(
                              Icons.calendar_today,
                              color: Colors.grey,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        label('Medical Record No'),
                        TextField(
                          controller: recordController,
                          decoration: boxStyle('e.g. MB-92815'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Ward dropdown
              label('Ward'),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: dropdownLook(),
                child: DropdownButton<String>(
                  value: selectedWard,
                  isExpanded: true,
                  underline: Container(), // hides the default line
                  items: [
                    DropdownMenuItem(
                      value: 'Cardiology',
                      child: Text('Cardiology'),
                    ),
                    DropdownMenuItem(
                      value: 'Orthopaedics',
                      child: Text('Orthopaedics'),
                    ),
                    DropdownMenuItem(
                      value: 'Maternity',
                      child: Text('Maternity'),
                    ),
                    DropdownMenuItem(
                      value: 'General Medicine',
                      child: Text('General Medicine'),
                    ),
                    DropdownMenuItem(
                      value: 'Paediatrics',
                      child: Text('Paediatrics'),
                    ),
                  ],
                  onChanged: (newValue) {
                    setState(() {
                      // The ! means "trust me, this is not empty"
                      selectedWard = newValue!;
                    });
                  },
                ),
              ),

              // Document type dropdown
              label('Primary Document Type'),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: dropdownLook(),
                child: DropdownButton<String>(
                  value: selectedType,
                  isExpanded: true,
                  underline: Container(),
                  items: [
                    DropdownMenuItem(
                      value: 'Lab Report',
                      child: Text('Lab Report'),
                    ),
                    DropdownMenuItem(
                      value: 'Discharge Summary',
                      child: Text('Discharge Summary'),
                    ),
                    DropdownMenuItem(
                      value: 'Referral Letter',
                      child: Text('Referral Letter'),
                    ),
                    DropdownMenuItem(
                      value: 'Prescription',
                      child: Text('Prescription'),
                    ),
                  ],
                  onChanged: (newValue) {
                    setState(() {
                      selectedType = newValue!;
                    });
                  },
                ),
              ),

              // Notes
              label('Clinical Intake Notes'),
              TextField(
                controller: notesController,
                maxLines: 4, // makes the box tall
                decoration: boxStyle(
                  'Enter any initial symptoms or priorities...',
                ),
              ),
              const SizedBox(height: 12),

              // The red error message
              Text(
                errorMessage,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 12),

              // Create button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: createPatient,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade600,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Create Patient Entry',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Cancel button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context); // go back one screen
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.blue.shade700,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Cancel & Return',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


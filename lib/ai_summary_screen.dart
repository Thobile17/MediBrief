import 'package:flutter/material.dart';
import 'models.dart';
import 'medical_history_screen.dart';

//AI Patient summary
// It is "Stateful" because the screen changes

class AiSummaryScreen extends StatefulWidget {
  final Patient patient; // the patient this screen is about

  const AiSummaryScreen({super.key, required this.patient});

  @override
  State<AiSummaryScreen> createState() => _AiSummaryScreenState();
}

class _AiSummaryScreenState extends State<AiSummaryScreen> {
  String summaryText = ''; // the summary on screen ('' = none yet)
  bool isLoading = false; // true while the "AI" is thinking

  // initState runs once, when the screen opens
  @override
  void initState() {
    super.initState();
    // Start with the saved summary, if the patient already has one
    summaryText = widget.patient.summary;
  }

  // The FAKE AI.
  // It builds a short summary from the patient's details.
  String buildSummary() {
    var p = widget.patient;

    String text =
        '${p.name} has a history of ${p.diagnosis.toLowerCase()} and is currently taking ${p.medication}. ';

    // Mention the latest record in the history
    if (p.history.length > 0) {
      var latest = p.history.last;
      text =
          text + 'The latest record is "${latest.title}" on ${dateToText(latest.date)}. ';
    } else {
      text = text + 'No previous records are on file yet. ';
    }

    // Mention allergies
    if (p.allergies.toLowerCase().contains('no allergies')) {
      text = text + 'There are no known allergies. ';
    } else {
      text = text + 'Known allergies: ${p.allergies}. ';
    }

    // Find the soonest appointment that is still in the future
    bool hasUpcoming = false;
    DateTime nextDate = DateTime.now();
    for (var a in p.appointments) {
      if (a.date.isAfter(DateTime.now())) {
        if (hasUpcoming == false || a.date.isBefore(nextDate)) {
          hasUpcoming = true;
          nextDate = a.date;
        }
      }
    }

    if (hasUpcoming == true) {
      text = text +
          'The patient is scheduled for a follow-up appointment on ${dateToText(nextDate)}.';
    } else {
      text = text + 'No follow-up appointment is booked yet.';
    }

    return text;
  }

  // The Generate button
  void generate() {
    setState(() {
      isLoading = true;
    });

    // Wait 2 seconds (pretending the AI is thinking),
    // then .then(...) runs and shows the summary
    Future.delayed(const Duration(seconds: 2)).then((value) {
      // mounted = is this screen still open?
      if (mounted) {
        setState(() {
          summaryText = buildSummary();
          isLoading = false;
        });
      }
    });
  }

  // The Save button: store the summary inside the patient
  void save() {
    widget.patient.summary = summaryText;
    setState(() {}); // redraw so the button changes to "Summary saved"

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Summary saved to the patient record')),
    );
  }

  // The View Full History button: open the Medical History screen
  void openHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MedicalHistoryScreen(patient: widget.patient),
      ),
    );
  }

 
  // SMALL RECIPES (functions that return a piece of the screen)

  // A light blue box with a small grey label and a bold value
  Widget infoBox(String label, String value, {String small = ''}) {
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

    return Container(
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
    );
  }

  // A big full-width button.
  // outlined = true gives a white button with a blue border.
  // onPressed = null gives a greyed-out button.
  Widget bigButton(String text, VoidCallback? onPressed, bool outlined) {
    Widget button;

    if (outlined == true) {
      button = OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.blue.shade700,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
      );
    } else {
      button = ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue.shade600,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(width: double.infinity, height: 50, child: button),
    );
  }

  // The green bar that appears once a summary exists
  Widget statusBar(bool isSaved) {
    // No summary yet, or still loading: show nothing
    if (summaryText == '' || isLoading == true) {
      return const SizedBox();
    }

    String message = 'Summary generated from patient records';
    if (isSaved == true) {
      message = 'Summary saved to the patient record';
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10),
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
              message,
              style: TextStyle(color: Colors.green.shade800),
            ),
          ),
        ],
      ),
    );
  }

  // THE SCREEN
  @override
  Widget build(BuildContext context) {
    var p = widget.patient;

    // Is the summary on screen the same as the saved one?
    bool isSaved = summaryText != '' && summaryText == p.summary;

    // What goes inside the summary box
    Widget summaryContent;
    if (isLoading == true) {
      summaryContent = const Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 12),
          Text('Analysing patient records...'),
        ],
      );
    } else if (summaryText == '') {
      summaryContent = const Text(
        'No summary yet. Tap Generate Summary to create one from the patient records.',
        style: TextStyle(color: Colors.grey),
      );
    } else {
      summaryContent = Text(summaryText, style: const TextStyle(height: 1.4));
    }

    // Build the list of buttons. Which ones appear depends on the situation.
    List<Widget> buttons = [];

    if (summaryText == '') {
      // No summary yet
      if (isLoading == true) {
        buttons.add(bigButton('ANALYSING...', null, false));
      } else {
        buttons.add(bigButton('GENERATE SUMMARY', generate, false));
      }
    } else {
      // A summary is on screen
      if (isSaved == true) {
        buttons.add(bigButton('SUMMARY SAVED', null, false));
      } else {
        buttons.add(bigButton('SAVE SUMMARY', save, false));
      }

      if (isLoading == true) {
        buttons.add(bigButton('ANALYSING...', null, true));
      } else {
        buttons.add(bigButton('REGENERATE SUMMARY', generate, true));
      }
    }

    // This button is always there
    buttons.add(bigButton('VIEW FULL HISTORY', openHistory, true));

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue.shade700,
        title: const Text('Patient Profile'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AI Patient Summary',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                "MediBrief has analysed the patient's stored medical information and created a short clinical summary.",
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),

              infoBox('PATIENT', p.name, small: 'Patient ID: ${p.recordNumber}'),
              infoBox('CURRENT DIAGNOSIS', p.diagnosis),
              infoBox('CURRENT MEDICATION', p.medication),
              infoBox('KNOWN ALLERGIES', p.allergies),

              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.auto_awesome, color: Colors.blue.shade700, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    'AI GENERATED SUMMARY',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // The summary box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade100),
                ),
                child: summaryContent,
              ),

              statusBar(isSaved),
              const SizedBox(height: 20),

              // The list of buttons we built above, shown in their own column
              Column(children: buttons),
            ],
          ),
        ),
      ),
    );
  }
}
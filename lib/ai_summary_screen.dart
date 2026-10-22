import 'package:flutter/material.dart';
import 'models.dart';
import 'medical_history_screen.dart';
import 'ai_service.dart';
import 'firestore_service.dart';

// AI Patient summary (for DOCTORS).
// The summary is normally already prepared when the nurse saves the patient.
// The doctor reads it, can make a new one, and saves it to mark it as reviewed.

class AiSummaryScreen extends StatefulWidget {
  final Patient patient; // the patient this screen is about

  const AiSummaryScreen({super.key, required this.patient});

  @override
  State<AiSummaryScreen> createState() => _AiSummaryScreenState();
}

class _AiSummaryScreenState extends State<AiSummaryScreen> {
  String summaryText = ''; // the summary on screen ('' = none yet)
  bool isLoading = false; // true while the AI is thinking

  // Our connections to Gemini and Firestore
  GeminiService gemini = GeminiService();
  FirestoreService store = FirestoreService();

  // initState runs once, when the screen opens
  @override
  void initState() {
    super.initState();
    // Start with the patient's summary (made when the nurse saved)
    summaryText = widget.patient.summary;

    // No summary yet? A doctor gets one straight away.
    if (summaryText == '' && loggedInRole == 'Doctor') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          generate();
        }
      });
    }
  }

  // The Generate button. It asks Gemini for a real summary.
  // "async" because we have to wait for Gemini to reply.
  void generate() async {
    setState(() {
      isLoading = true;
    });

    try {
      // patientToAiData turns the Patient into the information Gemini needs
      String result = await gemini.generatePatientSummary(
        patientToAiData(widget.patient),
      );

      // mounted = is this screen still open?
      if (!mounted) return;

      // A new summary has not been reviewed yet
      widget.patient.summary = result;
      widget.patient.summaryReviewed = false;
      widget.patient.summaryReviewedBy = '';
      widget.patient.summaryTime = DateTime.now().toIso8601String();

      setState(() {
        summaryText = result;
        isLoading = false;
      });
      AppFeedback.showSuccess(context, 'AI summary generated');
    } catch (e) {
      // Something went wrong (no internet, wrong model name, etc.)
      debugPrint('AI error: $e'); // the real reason shows in the terminal

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
      AppFeedback.showError(
        context,
        'Could not generate the summary. Please try again.',
      );
    }
  }

  // The Save button: the doctor has read the summary, so it is "reviewed"
  void save() async {
    var p = widget.patient;

    p.summary = summaryText;
    p.summaryReviewed = true;
    p.summaryReviewedBy = loggedInName;
    setState(() {}); // redraw so the button changes to "Summary saved"

    try {
      await store.savePatient(p);
      await store.addLog('Reviewed AI summary for ${p.name}');
      if (!mounted) return;
      AppFeedback.showSuccess(context, 'Summary reviewed and saved');
    } catch (e) {
      debugPrint('Save summary error: $e');

      // Undo
      p.summaryReviewed = false;
      p.summaryReviewedBy = '';

      if (!mounted) return;
      setState(() {});
      AppFeedback.showError(context, 'Could not save. Check your connection.');
    }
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

    String message = 'AI draft: waiting for your review';
    if (isSaved == true) {
      message = 'Reviewed and saved by ${widget.patient.summaryReviewedBy}';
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

  // The orange reminder that staff must check the AI's work
  Widget reviewWarning() {
    // No summary yet, or still loading: show nothing
    if (summaryText == '' || isLoading == true) {
      return const SizedBox();
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber, color: Colors.orange.shade800, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'AI-generated draft. This must be reviewed by healthcare staff before it is relied on.',
              style: TextStyle(color: Colors.orange.shade900),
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

    // Has the doctor already reviewed the summary on screen?
    bool isSaved =
        summaryText != '' && summaryText == p.summary && p.summaryReviewed;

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
      // SelectableText lets staff copy parts of the summary
      summaryContent = SelectableText(
        summaryText,
        style: const TextStyle(height: 1.4),
      );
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
        buttons.add(bigButton('SAVE SUMMARY', isLoading ? null : save, false));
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
              reviewWarning(),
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
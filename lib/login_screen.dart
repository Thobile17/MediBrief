import 'package:flutter/material.dart';
import 'models.dart';
import 'home_screen.dart';

// The login screen. It is "Stateful" because the screen changes
// (the eye button, and the red error message).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Controllers are like notebooks that remember what the user typed
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // true = dots are showing, false = real password is showing
  bool hidePassword = true;

  // The red message under the password box ('' means nothing to show)
  String errorMessage = '';

  // Runs when the Sign In button is pressed
  void signIn() {
    // trim() removes spaces at the start and end
    String email = emailController.text.trim();
    String password = passwordController.text;

    // Check 1: are both boxes filled in?
    if (email == '' || password == '') {
      setState(() {
        errorMessage = 'Please enter your email and password';
      });
      return; // stop here
    }

    // Check 2: look through the users list for a match
    bool found = false;
    for (var user in users) {
      if (user.email == email && user.password == password) {
        found = true;
        loggedInName = user.name; // this is to remember who logged in
        loggedInRole = user.role;
      }
    }

    if (found == false) {
      setState(() {
        errorMessage = 'Wrong email or password';
      });
      return;
    }

    // Everything is fine: go to the home screen.
    // pushReplacement swaps the screen, so Back cannot return to login.
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }

  // One recipe for how our text boxes look (to avoid having to write it again)
  InputDecoration boxStyle(String hint, {Widget? eyeButton}) {
    return InputDecoration(
      hintText: hint,
      suffixIcon: eyeButton,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),

              // The icon in the rounded blue square
              Center(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.medical_services_outlined,
                    size: 32,
                    color: Colors.blue.shade700,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Title and subtitle
              Center(
                child: Text(
                  'Welcome Back',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              const Center(
                child: Text(
                  'Sign in to your clinical workspace',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              const SizedBox(height: 32),

              // Email label and box
              Text(
                'Email Address',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: boxStyle('name@hospital.org'),
              ),
              const SizedBox(height: 20),

              // Password label and box
              Text(
                'Password',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: passwordController,
                obscureText: hidePassword,
                decoration: boxStyle(
                  'Enter your password',
                  eyeButton: IconButton(
                    icon: Icon(
                      hidePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () {
                      setState(() {
                        hidePassword = !hidePassword; // flip true <-> false
                      });
                    },
                  ),
                ),
              ),

              // Forgot password link on the right
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {},
                  child: Text(
                    'Forgot Password?',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade700,
                    ),
                  ),
                ),
              ),

              // The red error message (empty text = nothing visible)
              Text(
                errorMessage,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 12),

              // The sign in buton
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: signIn,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade600,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Sign In',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              // Test logins. DELETE this before the final presentation.
              const SizedBox(height: 24),
              const Center(
                child: Text(
                  'Test logins:\n'
                  'doctor@hospital.org / doctor123\n'
                  'nurse@hospital.org / nurse123',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
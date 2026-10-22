import 'package:flutter/material.dart';
import 'models.dart';
import 'home_screen.dart';
import 'admin_home_screen.dart';
import 'auth_service.dart';
import 'firestore_service.dart';

// The login screen. It is "Stateful" because the screen changes
// (the eye button, the loading state and the red error message).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Controllers are like notebooks that remember what the user typed
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // Our connections to Firebase
  final AuthService authService = AuthService();
  final FirestoreService store = FirestoreService();

  // true = dots are showing, false = real password is showing
  bool hidePassword = true;

  // true while we wait for Firebase to answer
  bool isLoading = false;

  // The red message under the password box ('' means nothing to show)
  String errorMessage = '';

  // Runs when the Sign In button is pressed.
  // "async" because we have to wait for Firebase to reply.
  void signIn() async {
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

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    if (useFirebase == true) {
      // Check 2 (Firebase): ask Firebase who this is
      try {
        Map<String, String> profile = await authService.login(
          email: email,
          password: password,
        );
        loggedInName = profile['name']!; // remember who logged in
        loggedInRole = profile['role']!;

        // Load the real patients and staff from Firestore
        await store.loadPatients();
        await store.loadUsers();
      } catch (e) {
        await authService.logout();
        loggedInName = '';
        loggedInRole = '';
        if (!mounted) return;
        setState(() {
          isLoading = false;
          errorMessage = e.toString().replaceAll('Exception: ', '');
        });
        return;
      }
    } else {
      // Check 2 (fake users): look through the users list for a match
      bool found = false;
      for (var user in users) {
        if (user.email == email && user.password == password) {
          found = true;
          loggedInName = user.name;
          loggedInRole = user.role;
        }
      }

      if (found == false) {
        setState(() {
          isLoading = false;
          errorMessage = 'Wrong email or password';
        });
        return;
      }
    }

    if (!mounted) return;
    setState(() {
      isLoading = false;
    });

    // Where should this person go? It depends on their role.
    if (loggedInRole == 'Administrator') {
      // Admin goes to the admin dashboard.
      // We use push (not pushReplacement) so the admin's logout button
      // can come back to this screen.
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const AdminHomeScreen()),
      );

      // The admin came back (logged out): sign out of Firebase too
      if (useFirebase == true) {
        await authService.logout();
      }
      loggedInName = '';
      loggedInRole = '';
      if (!mounted) return;
      passwordController.clear();
    } else {
      // Doctor or nurse goes to the home screen.
      // pushReplacement swaps the screen, so Back cannot return to login.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    }
  }

  // Runs when "Forgot Password?" is pressed
  void forgotPassword() async {
    String email = emailController.text.trim();

    if (email == '') {
      setState(() {
        errorMessage = 'Type your email first, then tap Forgot Password';
      });
      return;
    }

    if (useFirebase == false) {
      setState(() {
        errorMessage = 'Password reset needs Firebase to be switched on';
      });
      return;
    }

    try {
      await authService.resetPassword(email);
      if (!mounted) return;
      setState(() {
        errorMessage = '';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password reset email sent. Check your inbox.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    }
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
                  onPressed: forgotPassword,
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

              // The sign in button (switched off while we wait for Firebase)
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: isLoading ? null : signIn,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade600,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    isLoading ? 'Signing in...' : 'Sign In',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              // Test logins: only shown when the fake users are being used.
              if (useFirebase == false) ...[
                const SizedBox(height: 24),
                const Center(
                  child: Text(
                    'Test logins:\n'
                    'doctor@hospital.org / doctor123\n'
                    'nurse@hospital.org / nurse123\n'
                    'admin@hospital.org / admin123',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
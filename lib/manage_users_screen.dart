import 'package:flutter/material.dart';
import 'models.dart';
import 'auth_service.dart';
import 'firestore_service.dart';
import 'ai_service.dart';

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  final AuthService auth = AuthService();
  final FirestoreService store = FirestoreService();

  // true while the staff list is loading from Firestore
  bool isLoading = useFirebase;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    loadList();
  }

  // Reloads the staff list from Firestore
  void loadList() async {
    if (useFirebase == false) return;

    try {
      await store.loadUsers();
      errorMessage = '';
    } catch (e) {
      debugPrint('Load users error: $e');
      errorMessage = 'Could not load the staff list.';
    }

    if (!mounted) return;
    setState(() {
      isLoading = false;
    });
  }

  // The pop-up for adding a staff member
  void addUserDialog() {
    TextEditingController nameController = TextEditingController();
    TextEditingController emailController = TextEditingController();
    TextEditingController passwordController = TextEditingController();
    String role = 'Doctor';
    String error = ''; // red message inside the pop-up
    bool saving = false;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add User'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Full name'),
                    ),
                    TextField(
                      controller: emailController,
                      decoration: const InputDecoration(labelText: 'Email'),
                    ),
                    TextField(
                      controller: passwordController,
                      decoration: const InputDecoration(
                        labelText: 'Password (at least 6 characters)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButton<String>(
                      value: role,
                      isExpanded: true,
                      items: ['Doctor', 'Nurse', 'Administrator']
                          .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                          .toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          role = value!;
                        });
                      },
                    ),
                    Text(error, style: const TextStyle(color: Colors.red)),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: saving
                      ? null
                      : () async {
                          String name = nameController.text.trim();
                          String email = emailController.text.trim();
                          String password = passwordController.text;

                          // Check 1: all boxes filled in?
                          if (name == '' || email == '' || password == '') {
                            setDialogState(() {
                              error = 'Please fill in all the boxes';
                            });
                            return;
                          }

                          // Check 2: password long enough?
                          if (password.length < 6) {
                            setDialogState(() {
                              error = 'The password needs at least 6 characters';
                            });
                            return;
                          }

                          // Check 3: is the email already used?
                          bool emailTaken = false;
                          for (var user in users) {
                            if (user.email.toLowerCase() == email.toLowerCase()) {
                              emailTaken = true;
                            }
                          }
                          if (emailTaken) {
                            setDialogState(() {
                              error = 'That email is already used';
                            });
                            return;
                          }

                          setDialogState(() {
                            saving = true;
                            error = '';
                          });

                          try {
                            if (useFirebase == true) {
                              await auth.createStaffAccount(
                                name: name,
                                email: email,
                                password: password,
                                role: role,
                              );
                              await store.addLog('Added user $name ($role)');
                              await store.loadUsers();
                            } else {
                              users.add(AppUser(name, email, password, role));
                            }

                            if (!mounted) return;
                            Navigator.pop(dialogContext);
                            setState(() {});
                          } catch (e) {
                            setDialogState(() {
                              saving = false;
                              error = e.toString().replaceAll('Exception: ', '');
                            });
                          }
                        },
                  child: Text(saving ? 'Adding...' : 'Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // The switch: turns an account on or off
  void changeActive(AppUser user, bool value) async {
    setState(() {
      user.active = value;
    });

    try {
      await store.setUserActive(user.id, value);
      await store.addLog(
        '${value ? 'Activated' : 'Deactivated'} user ${user.name}',
      );
    } catch (e) {
      debugPrint('Change active error: $e');
      if (!mounted) return;
      setState(() {
        user.active = !value; // undo
      });
      AppFeedback.showError(context, 'Could not save the change.');
    }
  }

  // The bin button: removes a staff profile
  void removeUser(AppUser user) async {
    bool sure = await AppFeedback.showConfirmation(
      context,
      'Remove ${user.name}? They will no longer be able to log in.',
    );
    if (sure == false) return;

    try {
      await store.deleteUserProfile(user.id);
      await store.addLog('Removed user ${user.name}');
      if (!mounted) return;
      setState(() {
        users.remove(user);
      });
    } catch (e) {
      debugPrint('Remove user error: $e');
      if (!mounted) return;
      AppFeedback.showError(context, 'Could not remove the user.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage User Accounts'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        onPressed: addUserDialog,
        child: const Icon(Icons.person_add),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != ''
              ? Center(child: Text(errorMessage))
              : ListView.builder(
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    var user = users[index];

                    // The admin cannot deactivate or delete their own account
                    bool isMe = user.name == loggedInName;

                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.person, color: Colors.blue),
                        title: Text(user.name),
                        subtitle: Text('${user.role}  •  ${user.email}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Switch(
                              value: user.active,
                              onChanged: isMe
                                  ? null
                                  : (value) => changeActive(user, value),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.delete,
                                color: isMe ? Colors.grey : Colors.red,
                              ),
                              onPressed: isMe ? null : () => removeUser(user),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
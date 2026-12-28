import 'package:flutter/material.dart';

import '../services/api.dart';
import '../services/chat_socket.dart';
import '../services/session.dart';
import 'Home.dart';

// StatefulWidget allows the page to manage states and user interactions
class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<Register> {
  // Function to control the form state and validate the input fields
  // GlobalKey allows Flutter to access and validate the Form
  final _formKey = GlobalKey<FormState>();

  // TextEditingController allows us to retrieve values entered by the user
  final fullNameController = TextEditingController();
  final universityController = TextEditingController();
  final matriculeController = TextEditingController();
  final departmentController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  bool _busy = false;

  // Function to release all resources used by the controllers
  @override
  void dispose() {
    fullNameController.dispose();
    universityController.dispose();
    matriculeController.dispose();
    departmentController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _busy = true);
    try {
      final data = await Api.post('/auth/register', {
        'fullName': fullNameController.text.trim(),
        'university': universityController.text.trim(),
        'matricule': matriculeController.text.trim(),
        'department': departmentController.text.trim(),
        'password': passwordController.text,
      }, auth: false);
      await Session.save(
        token: data['token'] as String,
        user: Map<String, dynamic>.from(data['user'] as Map),
      );
      ChatSocket.instance.connect();
      if (!mounted) {
        return;
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } on ApiException catch (error) {
      _showError(error.message);
    } catch (_) {
      _showError('Cannot reach the messaging server');
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  void _showError(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Background color of the registration page
      backgroundColor: Colors.white,

      // Application bar
      appBar: AppBar(title: const Text('Register')),

      // Main content of the page
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          // Column allows us to display multiple widgets vertically
          child: Column(
            children: [
              // Registration page title
              const Text(
                'Campus Connect Registration',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),

              const SizedBox(height: 20),

              // ConstrainedBox limits the maximum width of the form
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),

                child: Form(
                  key: _formKey,

                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,

                    children: [
                      // Registration icon
                      const Icon(
                        Icons.app_registration,
                        size: 100,
                        color: Colors.blue,
                      ),

                      const SizedBox(height: 20),

                      // Registration screen heading
                      const Text(
                        'Register Screen',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.lightBlue,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Full Name input field
                      TextFormField(
                        controller: fullNameController,
                        decoration: const InputDecoration(
                          labelText: 'Full Name',
                          hintText: 'Enter your full name',
                          prefixIcon: Icon(Icons.person),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) => value == null || value.isEmpty
                            ? 'Please enter your full name'
                            : null,
                      ),
                      const SizedBox(height: 16),

                      // University input field
                      TextFormField(
                        controller: universityController,
                        decoration: const InputDecoration(
                          labelText: 'University',
                          hintText: 'Enter your university',
                          prefixIcon: Icon(Icons.school),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) => value == null || value.isEmpty
                            ? 'Please enter your university'
                            : null,
                      ),

                      const SizedBox(height: 15),
                      // Matricule input field
                      TextFormField(
                        controller: matriculeController,
                        decoration: const InputDecoration(
                          labelText: 'Matricule',
                          hintText: 'Enter your matricule',
                          prefixIcon: Icon(Icons.badge),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) => value == null || value.isEmpty
                            ? 'Please enter your matricule'
                            : null,
                      ),
                      const SizedBox(height: 15),

                      // Department input field
                      TextFormField(
                        controller: departmentController,
                        decoration: const InputDecoration(
                          labelText: 'Department',
                          hintText: 'Enter your department',
                          prefixIcon: Icon(Icons.house),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) => value == null || value.isEmpty
                            ? 'Please enter your department'
                            : null,
                      ),

                      const SizedBox(height: 15),

                      // Password input field
                      TextFormField(
                        controller: passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Password',
                          prefixIcon: Icon(Icons.lock),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) => value == null || value.isEmpty
                            ? 'Please enter your password'
                            : null,
                      ),

                      const SizedBox(height: 15),

                      // Confirm Password input field
                      TextFormField(
                        controller: confirmPasswordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Confirm Password',
                          prefixIcon: Icon(Icons.lock),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your confirm password';
                          }
                          if (value != passwordController.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 24),

                      // Register button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _busy ? null : _register,
                          child: Text(_busy ? 'Creating account...' : 'Register'),
                        ),
                      ),

                      // Navigation back to Login page
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Already have an account?"),

                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: const Text('Login'),
                          ),
                        ],
                      ),
                    ],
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

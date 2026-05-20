import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'onboarding_screen.dart';
import 'package:water_usage_calc_pro/database/database_helper.dart';

class AuthScreen extends StatefulWidget {
  @override
  _AuthScreenState createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;

  final _formKey = GlobalKey<FormState>();
  final dbHelper = DatabaseHelper();

  String email = '';
  String password = '';
  String name = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
  title: Text(isLogin ? "Login" : "Register"),
  actions: [
    IconButton(
      icon: Icon(Icons.info_outline),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => OnboardingScreen()),
        );
      },
    ),
  ],
),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Icon(Icons.water_drop, size: 80, color: Colors.blue),
              SizedBox(height: 20),

              // Name (only for register)
              if (!isLogin)
                TextFormField(
                  decoration: InputDecoration(labelText: "Name"),
                  onSaved: (value) => name = value!,
                ),

              SizedBox(height: 10),

              // Email
              TextFormField(
                decoration: InputDecoration(labelText: "Email"),
                keyboardType: TextInputType.emailAddress,
                onSaved: (value) => email = value!,
                validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Please enter email";
                }
                if (!value.contains("@")) {
                  return "Email must contain @";
                }
                return null;
              },
              ),

              SizedBox(height: 10),

              // Password
              TextFormField(
                decoration: InputDecoration(labelText: "Password"),
                obscureText: true,
                onSaved: (value) => password = value!,
                validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Please enter password";
                }
                if (value.length < 6) {
                  return "Password must be at least 6 characters";
                }
                return null;
                },
                ),

                SizedBox(height: 20),

              //Button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50),
                ),

                onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  _formKey.currentState!.save();

                  if (isLogin) {
                      // LOGIN FROM SQLITE
                      final user = await dbHelper.loginUser(email, password);

                      if (user != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                DashboardScreen(email: email),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text("Invalid email or password")),
                        );
                      }
                    } else {
                      // REGISTER TO SQLITE
                      await dbHelper.registerUser({
                        "name": name,
                        "email": email,
                        "password": password,
                      });

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              "Registered successfully! Please login"),
                        ),
                      );

                      setState(() {
                        isLogin = true;
                      });
                    }
                  }
                },

                child: Text(isLogin ? "Login" : "Register"),
              ),

                  SizedBox(height: 10),

              TextButton(
                onPressed: () {
                  setState(() {
                    isLogin = !isLogin;
                  });
                },
                child: Text(
                  isLogin
                      ? "Don't have an account? Register"
                      : "Already have an account? Login",
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

// TEMP screen (will replace with Dashboard later)
class PlaceholderScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text("Next: Dashboard Screen"),
      ),
    );
  }
}
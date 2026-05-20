import 'package:flutter/material.dart';
import 'package:water_usage_calc_pro/database/database_helper.dart';

class AddWaterScreen extends StatefulWidget {
  final String email;

  AddWaterScreen({required this.email});

  @override
  _AddWaterScreenState createState() => _AddWaterScreenState();
}

class _AddWaterScreenState extends State<AddWaterScreen> {
  final _formKey = GlobalKey<FormState>();

  //database
  final dbHelper = DatabaseHelper();

  String activity = "Shower";
  String customActivity = "";
  String liters = "";

  List<String> activities = [
    "Shower", 
    "Bathing (Tub)",
    "Laundry", 
    "Cooking",
    "Drinking",
    "Dishwashing",
    "Cleaning Floor",
    "Washing Car",
    "Watering Plants", 
    "Other"
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Add Water Usage"),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [

              // DROPDOWN
              DropdownButtonFormField(
                value: activity,
                items: activities.map((item) {
                  return DropdownMenuItem(
                    value: item,
                    child: Text(item),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    activity = value!;
                  });
                },
                decoration: InputDecoration(labelText: "Activity"),
              ),

              SizedBox(height: 20),

              // CUSTOM INPUT (ONLY SHOW IF "Other")
              if (activity == "Other")
                TextFormField(
                  decoration: InputDecoration(
                    labelText: "Enter Custom Activity",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    customActivity = value;
                  },
                ),

              if (activity == "Other")
                SizedBox(height: 15),

              // WATER INPUT
              TextFormField(
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Water Usage (Liters)",
                  border: OutlineInputBorder(),
                ),
                onSaved: (value) => liters = value!,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Enter amount";
                  }
                  return null;
                },
              ),

              SizedBox(height: 30),

              // SAVE BUTTON
              ElevatedButton.icon(
                icon: Icon(Icons.save),
                label: Text("Save"),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50),
                  backgroundColor: Colors.blue,
                ),
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();

                     String finalActivity = activity;

                      if (activity == "Other") {
                        finalActivity = customActivity;
                      }

                      if (finalActivity.isEmpty) return;
                      
                      try {
                      await dbHelper.insertWaterUsage({
                        "user_email": widget.email,
                        "activity": finalActivity,
                        "liters": double.parse(liters),
                        "date": DateTime.now().toString(),
                      });

                    print("✅ Data saved successfully");

                    if (context.mounted) {
                      Navigator.pop(context, true);
                    }
                  } catch (e) {
                      print("❌ Database error: $e");
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'add_water_screen.dart';
import 'auth_screen.dart';
import 'package:water_usage_calc_pro/database/database_helper.dart';

class DashboardScreen extends StatefulWidget {
  final String email;

  DashboardScreen({required this.email});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int selectedIndex = 0;
  String userName = "";
  String selectedFilter = "All";

final dbHelper = DatabaseHelper();
List<Map<String, dynamic>> history = [];

void loadData() async {
  final data = await dbHelper.getAllWaterUsage(widget.email);

  String today = DateTime.now().toString().substring(0, 10);

  double todayTotal = 0;
  double weekTotal = 0;
  double allTotal = 0;

  DateTime now = DateTime.now();
  DateTime startOfWeek = now.subtract(Duration(days: 7));

  for (var item in data) {
    double liters = double.parse(item["liters"].toString());
    
    DateTime itemDate = DateTime.parse(item["date"].toString());

    allTotal += liters;

    // TODAY
    if (itemDate.toString().startsWith(today)) {
      todayTotal += liters;
    }

    // WEEK (last 7 days)
    if (itemDate.isAfter(startOfWeek)) {
      weekTotal += liters;
    }
  }

  setState(() {
    history = data;
    todayUsage = todayTotal;
    weeklyUsage = weekTotal;
    averageUsage = data.isNotEmpty ? allTotal / data.length : 0;
  });
}

@override
void initState() {
  super.initState();
  loadData();
  loadUser();
}

  // Data 
  double todayUsage = 0;
  double weeklyUsage = 0;
  double averageUsage = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Water Usage Dashboard"),
        backgroundColor: Colors.blue,
      ),

      // 🔥 SWITCH SCREEN HERE
      body: _getSelectedScreen(),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        selectedItemColor: Colors.blue,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: "History",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }

      // 🔥 SCREEN SWITCHER
      Widget _getSelectedScreen() {
        if (selectedIndex == 0) return _buildHomeScreen();
        if (selectedIndex == 1) return _buildHistoryScreen();
        return _buildProfileScreen();
      }

    //load user name from db
    void loadUser() async {
      final db = await dbHelper.database;

      final result = await db.query(
        "user",
        where: "email = ?",
        whereArgs: [widget.email],
      );

      if (result.isNotEmpty) {
        setState(() {
          userName = result.first["name"].toString();
        });
      }
    }

        /* void updateUserName(String newName) async {
        final db = await dbHelper.database;

        await db.update(
          "user",
          {"name": newName},
          where: "email = ?",
          whereArgs: [widget.email],
        );

        setState(() {
          userName = newName;
        });
      } */

    List<Map<String, dynamic>> getFilteredHistory() {
      DateTime now = DateTime.now();
      DateTime startOfWeek = now.subtract(Duration(days: 7));
      String today = now.toString().substring(0, 10);

      if (selectedFilter == "Today") {
        return history.where((item) {
          return item["date"].toString().startsWith(today);
        }).toList();
      }

      if (selectedFilter == "Week") {
        return history.where((item) {
          DateTime d = DateTime.parse(item["date"]);
          return d.isAfter(startOfWeek);
        }).toList();
      }

      return history; // All
    }

    //showUpdateDialog
    void _showUpdateDialog(Map item) {
      TextEditingController controller =
          TextEditingController(text: item["liters"].toString());

      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text("Update Water Usage"),
            content: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: "Liters"),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("Cancel"),
              ),
              TextButton(
                onPressed: () async {
                  await dbHelper.updateWaterUsage(item["id"], {
                    "activity": item["activity"],
                    "liters": double.parse(controller.text),
                    "date": item["date"],
                  });

                  Navigator.pop(context);
                  loadData();
                },
                child: Text("Update"),
              ),
            ],
          );
        },
      );
    }

      // 🏠 HOME SCREEN
      Widget _buildHomeScreen() {
      return Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Hey buddy, ready to track? 💧",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 10),

            // SUMMARY CARDS
            Row(
              children: [
                Expanded(
                  child: _buildCard("Today", "${todayUsage}L", Colors.blue),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: _buildCard("Week", "${weeklyUsage}L", Colors.lightBlue),
                ),
              ],
            ),

            SizedBox(height: 10),

            _buildCard(
              "Average Usage",
              "${averageUsage.toStringAsFixed(2)}L/day",
              Colors.cyan,
            ),

            SizedBox(height: 20),

            // ADD BUTTON
            ElevatedButton.icon(
              icon: Icon(Icons.add),
              label: Text("Add Water Usage"),
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 50),
                backgroundColor: Colors.blue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddWaterScreen(email: widget.email),
                  ),
                ).then((_) {
                    loadData();
                });
              },
            ),

            SizedBox(height: 10),

            // HISTORY SECTION
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Recent Activity",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),

            SizedBox(height: 10),

            // 🔥 DYNAMIC LIST
            Expanded(
              child: ListView.builder(
                itemCount: history.length,
                itemBuilder: (context, index) {
                  final item = history[index];
                  return _buildHistoryItem(item);
                },
              ),
            ),
          ],
        ),
      );
      }


      // 📜 HISTORY SCREEN
  Widget _buildHistoryScreen() {
    final filtered = getFilteredHistory();

  return Column(
    children: [
      // 🔥 FILTER BUTTONS (THIS IS NOW VISIBLE)
      Padding(
        padding: const EdgeInsets.all(8.0),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        FilterChip(
          label: Text("All"),
          selected: selectedFilter == "All",
          onSelected: (_) {
            setState(() {
              selectedFilter = "All";
            });
          },
        ),
        FilterChip(
          label: Text("Today"),
          selected: selectedFilter == "Today",
          onSelected: (_) {
            setState(() {
              selectedFilter = "Today";
            });
          },
        ),
        FilterChip(
          label: Text("Week"),
          selected: selectedFilter == "Week",
          onSelected: (_) {
            setState(() {
              selectedFilter = "Week";
            });
              },
            ),
          ],
        ),
      ),
        
        Expanded(
          child: ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: filtered.length,
          itemBuilder: (context, index) {
          final item = filtered[index];

          return _buildHistoryItem(item);
         },
        ),
      ),
    ],
  );
}

  // 👤 PROFILE SCREEN
  Widget _buildProfileScreen() {

  return StatefulBuilder(
    builder: (context, setStateProfile) {
      return Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // PROFILE HEADER
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 45,
                    backgroundColor: Colors.blue.shade100,
                    child: Icon(
                      Icons.person,
                      size: 50,
                      color: Colors.blue,
                    ),
                  ),
                  SizedBox(height: 10),

                  Text(
                    userName.isEmpty ? widget.email : userName,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(
                    "Water Tracker User",
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),

            SizedBox(height: 30),

            // SUMMARY BOX
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: Icon(Icons.water_drop, color: Colors.blue),
                title: Text("Total Today Usage"),
                trailing: Text("${todayUsage}L"),
              ),
            ),

            SizedBox(height: 10),

            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: Icon(Icons.calendar_today, color: Colors.blue),
                title: Text("Weekly Usage"),
                trailing: Text("${weeklyUsage}L"),
              ),
            ),

            SizedBox(height: 20),

            /* EDIT NAME
            Text(
              "Edit Name",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 8),

            TextField(
              controller: nameController,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Enter your name",
              ),
              onChanged: (value) {
                setStateProfile(() {});
              },
            ),

            SizedBox(height: 20),

            //Edit Save button
            ElevatedButton(
            onPressed: () {
              updateUserName(nameController.text);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Name updated successfully")),
              );
            },
            child: Text("Save Name"),
          ),

            SizedBox(height: 20), */

            // LOGOUT BUTTON
            ElevatedButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text("Logout"),
                    content: Text("Are you sure you want to logout?"),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context); // close dialog
                        },
                        child: Text("Cancel"),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (context) => AuthScreen()),
                            (route) => false,
                          );
                        },
                        child: Text(
                          "Logout",
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                minimumSize: Size(double.infinity, 50),
              ),
              child: Text("Logout"),
            ),
          ],
        ),
      );
    },
  );
}

  // CARD WIDGET
  Widget _buildCard(String title, String value, Color color) {
  return Card(
    elevation: 5,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15),
    ),
    child: Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: LinearGradient(
          colors: [color.withOpacity(0.7), color],
        ),
      ),
      child: Column(
        children: [
          Icon(Icons.water_drop, color: Colors.white, size: 30),
          SizedBox(height: 10),
          Text(
            title,
            style: TextStyle(color: Colors.white),
          ),
          SizedBox(height: 5),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    ),
  );
}

  // HISTORY ITEM
  Widget _buildHistoryItem(Map item) {
  return Card(
    margin: EdgeInsets.symmetric(vertical: 5),
    child: ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.blue.shade100,
        child: Icon(Icons.water_drop, color: Colors.blue),
      ),
      title: Text("${item["activity"]} - ${item["liters"]}L"),
      subtitle: Text(item["date"].toString()),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
           // UPDATE BUTTON
          IconButton(
            icon: Icon(Icons.edit, color: Colors.orange),
            onPressed: () {
              _showUpdateDialog(item);
            },
          ),

          // DELETE BUTTON
          IconButton(
            icon: Icon(Icons.delete, color: Colors.red),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    title: Text("Delete Record"),
                    content: Text("Are you sure you want to delete this record?"),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context); // close dialog
                        },
                        child: Text("Cancel"),
                      ),

                      TextButton(
                        onPressed: () async {
                          await dbHelper.deleteWaterUsage(item["id"]);
                          Navigator.pop(context); // close dialog
                          loadData(); // refresh list
                        },
                        child: Text(
                          "Delete",
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),

        ],
      ),
    ),
  );
}
}
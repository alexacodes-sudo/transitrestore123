import 'package:flutter/material.dart';
import '../AppService.dart'; // make sure this is correct path

// ===================== SCREEN =====================
class Adminprofile extends StatefulWidget {
  const Adminprofile({super.key});

  @override
  State<Adminprofile> createState() => _AdminprofileState();
}

// ===================== STATE =====================
class _AdminprofileState extends State<Adminprofile> {

  // ===================== COUNT VARIABLES =====================
  int lost = 0;
  int match = 0;
  int delivery = 0;

  @override
  void initState() {
    super.initState();

    // ===================== LOAD INITIAL DATA =====================
    loadCounts();
  }

  // ===================== LOAD COUNTS FROM DATABASE =====================
  void loadCounts() async {

    // FETCH COUNTS FROM DATASERVICE
    lost = await DataService.getLostCount();
    match = await DataService.getMatchCount();
    delivery = await DataService.getDeliveryCount();

    // REFRESH UI AFTER FETCH
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // ===================== APP BAR =====================
      appBar: AppBar(
        title: const Text("Admin Profile"),
      ),

      // ===================== MAIN BODY =====================
      body: Padding(

        // ===================== PAGE PADDING =====================
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            // ===================== PROFILE AVATAR =====================
            const CircleAvatar(
              radius: 40,
              backgroundColor: Colors.blue,
              child: Icon(Icons.person, size: 40, color: Colors.white),
            ),

            const SizedBox(height: 15),

            // ===================== ADMIN NAME =====================
            const Text(
              "Admin",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            // ===================== LOST ITEMS COUNT =====================
            ListTile(
              leading: const Icon(Icons.report),
              title: const Text("Total Lost Items"),
              trailing: Text(lost.toString()),
            ),

            // ===================== MATCHES COUNT =====================
            ListTile(
              leading: const Icon(Icons.compare),
              title: const Text("Total Matches"),
              trailing: Text(match.toString()),
            ),

            // ===================== DELIVERY COUNT =====================
            ListTile(
              leading: const Icon(Icons.local_shipping),
              title: const Text("Delivery Requests"),
              trailing: Text(delivery.toString()),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import '../AppService.dart'; // Your DB or Firebase service
import 'MatchesPage.dart';
import 'DeliveryPage.dart';

// ===================== SCREEN =====================
class LostItemsPage extends StatefulWidget {
  const LostItemsPage({super.key});

  @override
  State<LostItemsPage> createState() => _LostItemsPageState();
}

// ===================== STATE =====================
class _LostItemsPageState extends State<LostItemsPage> {

  // ===================== DATA STORAGE =====================
  List<Map<String, dynamic>> lostReports = [];

  @override
  void initState() {
    super.initState();

    // ===================== LOAD INITIAL DATA =====================
    loadLostReports();
  }

  // ===================== FETCH LOST REPORTS =====================
  void loadLostReports() async {

    // GET DATA FROM DATABASE
    lostReports = await DataService.getUserReports();

    // REFRESH UI
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // ===================== BACKGROUND =====================
      backgroundColor: Colors.grey[100],

      // ===================== APP BAR =====================
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,

        // ===================== TITLE (LOGO + NAME) =====================
        title: Row(
          children: [
            Image.asset(
              "assets/icons/logoorig-removebg-preview.png",
              height: 35,
            ),
            const SizedBox(width: 8),
            const Text(
              "TransitRestore",
              style: TextStyle(color: Colors.black),
            ),
          ],
        ),

        // ===================== ACTIONS (NOTIFICATION + PROFILE) =====================
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none, color: Colors.black),
          ),

          Row(
            children: const [
              Text("Admin", style: TextStyle(color: Colors.black)),
              SizedBox(width: 6),
              CircleAvatar(
                radius: 16,
                backgroundColor: Colors.blue,
                child: Icon(Icons.person, color: Colors.white, size: 18),
              )
            ],
          ),

          const SizedBox(width: 12),
        ],
      ),

      // ===================== MAIN BODY =====================
      body: lostReports.isEmpty

      // ===================== EMPTY STATE =====================
          ? const Center(child: Text("No lost item reports yet."))

      // ===================== LIST VIEW =====================
          : ListView.builder(
        itemCount: lostReports.length,

        itemBuilder: (context, index) {

          // GET CURRENT REPORT
          final report = lostReports[index];

          return Card(

            // ===================== CARD DESIGN =====================
            margin: const EdgeInsets.all(10),

            child: ListTile(

              // ===================== ITEM TITLE =====================
              title: Text(report['itemKind'] ?? "Item"),

              // ===================== ITEM DETAILS =====================
              subtitle: Text(
                "Bus: ${report['busNumber'] ?? '-'} | "
                    "Date: ${report['date'] ?? '-'}",
              ),

              // ===================== ACTION BUTTON =====================
              trailing: IconButton(
                icon: const Icon(Icons.check_circle, color: Colors.green),

                // NAVIGATE TO MATCHES PAGE
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MatchesPage(
                        reportId: report['id'],
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
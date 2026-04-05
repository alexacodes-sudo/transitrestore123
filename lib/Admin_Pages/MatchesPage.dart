import 'package:flutter/material.dart';
import '../AppService.dart';
import '../User_Pages/UserDelivery.dart';

// ===================== SCREEN =====================
class MatchesPage extends StatefulWidget {
  final int? reportId; // optional for Admin homepage
  const MatchesPage({super.key, this.reportId});

  @override
  State<MatchesPage> createState() => _MatchesPageState();
}

// ===================== STATE =====================
class _MatchesPageState extends State<MatchesPage> {

  // ===================== MATCH DATA =====================
  List<Map<String, dynamic>> matchedReports = [];

  @override
  void initState() {
    super.initState();

    // ===================== LOAD MATCHES =====================
    loadMatches();
  }

  // ===================== FETCH MATCH DATA =====================
  void loadMatches() async {
    if (!mounted) return;

    List<Map<String, dynamic>> reports = [];

    // IF REPORT ID EXISTS → GET MATCHES
    if (widget.reportId != null) {
      reports = await DataService.getMatchesForUserReport(widget.reportId!);
    }

    if (!mounted) return;

    setState(() {
      matchedReports = reports;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // ===================== BACKGROUND =====================
      backgroundColor: Colors.grey[100],

      // ===================== APP BAR =====================
      appBar: AppBar(title: const Text("Matches")),

      // ===================== BODY =====================
      body: matchedReports.isEmpty

      // ===================== EMPTY STATE =====================
          ? const Center(child: Text("No matches found."))

      // ===================== MATCH LIST =====================
          : ListView.builder(
        itemCount: matchedReports.length,

        itemBuilder: (context, index) {

          // ===================== GET MATCH DATA =====================
          final match = matchedReports[index];

          final user = match['userReport'];
          final admin = match['adminReport'];

          return Card(

            // ===================== CARD DESIGN =====================
            color: Colors.white,
            margin: const EdgeInsets.all(10),

            child: ListTile(

              // ===================== ITEM TITLE =====================
              title: Text(admin['kind'] ?? "Item"),

              // ===================== ITEM DETAILS =====================
              subtitle: Text(
                "Color: ${admin['color'] ?? '-'}\n"
                    "Brand: ${admin['brand'] ?? '-'}\n"
                    "Bus: ${admin['busPlate'] ?? '-'}",
              ),

              // ===================== DELIVERY BUTTON =====================
              trailing: IconButton(
                icon: const Icon(Icons.local_shipping, color: Colors.blue),

                // NAVIGATE TO DELIVERY PAGE
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => UserDeliveryPage(
                        userReport: user,
                        adminReport: admin,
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
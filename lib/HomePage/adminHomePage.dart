import 'package:flutter/material.dart';
import '../AppService.dart'; // SQLite service
import '../Admin_Pages/LostItemPage.dart';
import '../Admin_Pages/MatchesPage.dart';
import '../Admin_Pages/DeliveryPage.dart';

// ===================== SCREEN =====================
class Adminhomepage extends StatefulWidget {
  const Adminhomepage({super.key});

  @override
  State<Adminhomepage> createState() => _AdminhomepageState();
}

// ===================== STATE =====================
class _AdminhomepageState extends State<Adminhomepage> {

  // ===================== DATA COUNTS =====================
  int lostCount = 0;
  int matchCount = 0;
  int deliveryCount = 0;

  // ===================== NAVIGATION STATE =====================
  int currentIndex = 4; // Default selected tab (Admin)

  @override
  void initState() {
    super.initState();

    // ===================== INITIAL DATA LOAD =====================
    loadCounts();
  }

  // ===================== LOAD COUNTS FROM DATABASE =====================
  void loadCounts() async {
    lostCount = await DataService.getLostCount();
    matchCount = await DataService.getMatchCount();
    deliveryCount = await DataService.getDeliveryCount();

    // REFRESH UI AFTER FETCHING DATA
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // ===================== BACKGROUND COLOR =====================
      backgroundColor: Colors.grey[100],

      // ===================== MAIN BODY =====================
      body: SafeArea(
        child: Padding(

          // ===================== PAGE PADDING =====================
          padding: const EdgeInsets.all(16),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ===================== TOP BAR =====================
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [

                  // ===================== LEFT: LOGO + APP NAME =====================
                  Row(
                    children: [
                      Image.asset(
                        "assets/icons/logoorig-removebg-preview.png",
                        height: 35,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        "TransitRestore",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  // ===================== RIGHT: NOTIFICATION + PROFILE =====================
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.notifications_none),
                        onPressed: () {},
                      ),
                      const SizedBox(width: 8),

                      // ADMIN PROFILE DISPLAY
                      Row(
                        children: const [
                          Text("Admin"),
                          SizedBox(width: 6),
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: Colors.blue,
                            child: Icon(Icons.person, color: Colors.white, size: 18),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // ===================== DASHBOARD TITLE =====================
              const Text(
                "Admin Dashboard",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              // ===================== TOP ROW (2 BOXES) =====================
              Row(
                children: [

                  // LOST ITEMS BOX
                  Expanded(
                    child: dashboardBox(
                      title: "Lost Item",
                      count: lostCount,
                      icon: Icons.report,

                      // NAVIGATION TO LOST ITEMS PAGE
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const LostItemsPage()),
                        ).then((_) => loadCounts()); // refresh after return
                      },
                    ),
                  ),

                  const SizedBox(width: 10),

                  // MATCHES BOX
                  Expanded(
                    child: dashboardBox(
                      title: "Matches",
                      count: matchCount,
                      icon: Icons.compare_arrows,

                      // NAVIGATION TO MATCHES PAGE
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const MatchesPage()),
                        ).then((_) => loadCounts());
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              // ===================== DELIVERY BOX =====================
              dashboardBox(
                title: "Delivery Request",
                count: deliveryCount,
                icon: Icons.local_shipping,

                // NAVIGATION TO DELIVERY PAGE
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AdminDeliveryPage()),
                  ).then((_) => loadCounts());
                },
              ),
            ],
          ),
        ),
      ),

      // ===================== BOTTOM NAVIGATION BAR =====================
      bottomNavigationBar: BottomNavigationBar(

        // CURRENT SELECTED TAB
        currentIndex: currentIndex,

        // COLORS
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,

        // ===================== TAB CLICK HANDLER =====================
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });

          // ===================== NAVIGATION LOGIC =====================
          switch (index) {

            case 0:
            // HOME PAGE (NOT IMPLEMENTED)
              break;

            case 1:
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LostItemsPage()),
              ).then((_) => loadCounts());
              break;

            case 2:
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MatchesPage()),
              ).then((_) => loadCounts());
              break;

            case 3:
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminDeliveryPage()),
              ).then((_) => loadCounts());
              break;

            default:
              break;
          }
        },

        // ===================== NAV ITEMS =====================
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.report), label: "Report"),
          BottomNavigationBarItem(icon: Icon(Icons.compare), label: "Matches"),
          BottomNavigationBarItem(icon: Icon(Icons.local_shipping), label: "Delivery"),
          BottomNavigationBarItem(icon: Icon(Icons.admin_panel_settings), label: "Admin"),
        ],
      ),
    );
  }

  // ===================== DASHBOARD BOX WIDGET =====================
  Widget dashboardBox({
    required String title,
    required int count,
    required IconData icon,
    required VoidCallback onTap,
  }) {

    // CLICKABLE CARD
    return GestureDetector(
      onTap: onTap,

      child: Container(
        height: 120,
        padding: const EdgeInsets.all(16),

        // ===================== BOX DESIGN =====================
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              blurRadius: 8,
            ),
          ],
        ),

        // ===================== BOX CONTENT =====================
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ICON
            Icon(icon, size: 30, color: Colors.blue),

            const Spacer(),

            // COUNT + TITLE
            Text(
              "$count: $title",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}